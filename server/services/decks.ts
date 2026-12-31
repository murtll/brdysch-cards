import { randomBytes } from "node:crypto";
import { sql } from "kysely";
import { computeNextReview, normalizeSrsSettings } from "../../shared/srs";
import type {
  BoardMemberInput,
  BoardRole,
  CardProgressPublic,
  CardPublic,
  DeckAccessRole,
  DeckInvitePublic,
  DeckMemberPreview,
  DeckMemberPublic,
  DeckPublic,
  DeckRecipient,
  DeckShareRole,
  RecipientMode,
  ReviewLogInput,
  ReviewRating,
  SrsSettings,
} from "../../shared/types";
import { fetchIdUsersBatch } from "../auth/idClient";
import { db, withTransaction, type Trx } from "../db/index";
import type { CardProgressTable } from "../db/schema";
import { fetchUserBoardsFromBrdysch } from "../lib/boardsClient";
import { ApiError } from "../lib/errors";
import { newId } from "../lib/ids";

type DeckRow = {
  id: string;
  kind: "personal" | "board";
  owner_id: string;
  title: string;
  description: string;
  language: string;
  srs_settings: SrsSettings | null;
  source_deck_id: string | null;
  board_id: string | null;
  board_title: string;
  widget_element_id: string | null;
  recipient_mode: RecipientMode;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
};

type CardRow = {
  id: string;
  deck_id: string;
  front: string;
  back: string;
  example: string;
  created_by: string;
  position: number;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
};

function normalizeCardFront(front: string): string {
  return front.trim().slice(0, 500).toLowerCase();
}

async function findDuplicateCardByFront(
  trx: Trx,
  deckId: string,
  normalizedFront: string,
  excludeCardId?: string,
): Promise<{ id: string } | undefined> {
  if (!normalizedFront) return undefined;
  let query = trx
    .selectFrom("cards")
    .select(["id"])
    .where("deck_id", "=", deckId)
    .where("deleted_at", "is", null)
    .where(sql<boolean>`lower(btrim(front)) = ${normalizedFront}`);
  if (excludeCardId) {
    query = query.where("id", "!=", excludeCardId);
  }
  return query.executeTakeFirst();
}

function toProgressPublic(row: {
  state: CardProgressTable["state"];
  due_at: number;
  interval_days: number;
  ease_factor: number;
  reps: number;
  lapses: number;
  easy_streak?: number;
  learned?: boolean;
  last_reviewed_at: number | null;
  updated_at: number;
}): CardProgressPublic {
  return {
    state: row.state,
    dueAt: row.due_at,
    intervalDays: row.interval_days,
    easeFactor: row.ease_factor,
    reps: row.reps,
    lapses: row.lapses,
    easyStreak: row.easy_streak ?? 0,
    learned: Boolean(row.learned),
    lastReviewedAt: row.last_reviewed_at,
    updatedAt: row.updated_at,
  };
}

function toCardPublic(row: CardRow, progress: CardProgressPublic | null = null): CardPublic {
  return {
    id: row.id,
    deckId: row.deck_id,
    front: row.front,
    back: row.back,
    example: row.example,
    createdBy: row.created_by,
    position: row.position,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    progress,
  };
}

function toDeckPublic(
  row: DeckRow,
  opts: {
    canEdit: boolean;
    isOwner?: boolean;
    accessRole?: DeckAccessRole;
    memberCount?: number;
    membersPreview?: DeckMemberPreview[];
    cardCount: number;
    dueCount: number;
  },
): DeckPublic {
  const isOwner = opts.isOwner ?? row.kind === "personal";
  const accessRole: DeckAccessRole =
    opts.accessRole ?? (isOwner ? "owner" : opts.canEdit ? "editor" : "viewer");
  return {
    id: row.id,
    kind: row.kind,
    ownerId: row.owner_id,
    title: row.title,
    description: row.description,
    language: row.language || "en-US",
    srsSettings: normalizeSrsSettings(row.srs_settings),
    sourceDeckId: row.source_deck_id,
    boardId: row.board_id,
    boardTitle: row.board_title || null,
    widgetElementId: row.widget_element_id,
    recipientMode: row.recipient_mode,
    canEdit: opts.canEdit,
    isOwner,
    accessRole,
    memberCount: opts.memberCount ?? 1,
    membersPreview: opts.membersPreview ?? [],
    cardCount: opts.cardCount,
    dueCount: opts.dueCount,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
  };
}

async function buildDeckMemberSummaries(
  deckRows: readonly DeckRow[],
  trx: Trx = db,
): Promise<Map<string, { memberCount: number; membersPreview: DeckMemberPreview[] }>> {
  const out = new Map<string, { memberCount: number; membersPreview: DeckMemberPreview[] }>();
  if (deckRows.length === 0) return out;

  const deckIds = deckRows.map((d) => d.id);
  const memberRows = await trx
    .selectFrom("deck_members")
    .selectAll()
    .where("deck_id", "in", deckIds)
    .where("included", "=", true)
    .orderBy("created_at", "asc")
    .execute();

  const membersByDeck = new Map<string, typeof memberRows>();
  for (const m of memberRows) {
    const list = membersByDeck.get(m.deck_id) ?? [];
    list.push(m);
    membersByDeck.set(m.deck_id, list);
  }

  const idsToFetch = new Set<string>();
  for (const d of deckRows) {
    const rows = membersByDeck.get(d.id) ?? [];
    const otherPersonalMembers = d.kind === "personal" ? rows.filter((r) => r.user_id !== d.owner_id) : rows;
    if (d.kind === "board" || otherPersonalMembers.length > 0) {
      if (d.kind === "personal") idsToFetch.add(d.owner_id);
      for (const r of otherPersonalMembers) idsToFetch.add(r.user_id);
    }
  }

  const idUsers =
    idsToFetch.size > 0
      ? await fetchIdUsersBatch(Array.from(idsToFetch)).catch(() => new Map())
      : new Map();

  for (const d of deckRows) {
    const rows = membersByDeck.get(d.id) ?? [];
    if (d.kind === "personal") {
      const others = rows.filter((r) => r.user_id !== d.owner_id);
      if (others.length === 0) {
        out.set(d.id, { memberCount: 1, membersPreview: [] });
        continue;
      }
      const preview: DeckMemberPreview[] = [
        {
          userId: d.owner_id,
          name: idUsers.get(d.owner_id)?.name ?? "Owner",
          role: "owner",
        },
        ...others.map((r) => ({
          userId: r.user_id,
          name: idUsers.get(r.user_id)?.name ?? "Member",
          role: (r.share_role === "editor" ? "editor" : "viewer") as DeckAccessRole,
        })),
      ];
      out.set(d.id, { memberCount: 1 + others.length, membersPreview: preview.slice(0, 6) });
    } else {
      const preview: DeckMemberPreview[] = rows.map((r) => ({
        userId: r.user_id,
        name: idUsers.get(r.user_id)?.name ?? "Member",
        role: (r.board_role === "teacher" ? "editor" : "viewer") as DeckAccessRole,
      }));
      out.set(d.id, { memberCount: Math.max(1, rows.length), membersPreview: preview.slice(0, 6) });
    }
  }

  return out;
}

async function deckStatsForUser(
  userId: string,
  deckIds: readonly string[],
  now: number,
  trx: Trx = db,
): Promise<Map<string, { cardCount: number; dueCount: number }>> {
  const stats = new Map<string, { cardCount: number; dueCount: number }>();
  if (deckIds.length === 0) return stats;

  const rows = await trx
    .selectFrom("cards as c")
    .leftJoin("card_progress as p", (join) =>
      join.onRef("p.card_id", "=", "c.id").on("p.user_id", "=", userId),
    )
    .select([
      "c.deck_id",
      (eb) => eb.fn.count<string>("c.id").as("card_count"),
      (eb) =>
        eb.fn
          .count<string>("c.id")
          .filterWhere((w) => w.and([w.or([w("p.learned", "is", null), w("p.learned", "=", false)]), w.or([w("p.due_at", "is", null), w("p.due_at", "<=", now)])]))
          .as("due_count"),
    ])
    .where("c.deck_id", "in", [...deckIds])
    .where("c.deleted_at", "is", null)
    .groupBy("c.deck_id")
    .execute();

  for (const row of rows) {
    stats.set(row.deck_id, {
      cardCount: Number(row.card_count),
      dueCount: Number(row.due_count),
    });
  }
  return stats;
}

/** Pull-sync fallback against brdysch in case a board membership webhook was missed. */
export async function reconcileUserBoards(userId: string): Promise<void> {
  const boards = await fetchUserBoardsFromBrdysch(userId);
  if (boards === null) return;

  const byBoardId = new Map<string, { role: BoardRole; title: string }>();
  for (const b of boards) byBoardId.set(b.boardId, { role: b.role, title: b.title });

  const now = Date.now();
  await withTransaction(async (trx) => {
    // 1. Existing memberships on boards the user is no longer part of -> snapshot to personal & remove
    const existingLinks = await trx
      .selectFrom("deck_members as dm")
      .innerJoin("decks as d", "d.id", "dm.deck_id")
      .select(["d.id as deck_id", "d.board_id", "d.title", "d.recipient_mode", "dm.source", "dm.board_role"])
      .where("dm.user_id", "=", userId)
      .where("d.kind", "=", "board")
      .where("d.deleted_at", "is", null)
      .execute();

    for (const link of existingLinks) {
      if (!link.board_id) continue;
      const info = byBoardId.get(link.board_id);
      const role = info?.role;
      if (role === undefined) {
        await snapshotDeckToPersonalForUser(trx, link.deck_id, link.title, userId, now);
        await trx
          .deleteFrom("deck_members")
          .where("deck_id", "=", link.deck_id)
          .where("user_id", "=", userId)
          .execute();
      } else {
        if (info && info.title.trim() !== "") {
          await trx
            .updateTable("decks")
            .set({ board_title: info.title.trim().slice(0, 120) })
            .where("id", "=", link.deck_id)
            .where("board_title", "!=", info.title.trim().slice(0, 120))
            .execute();
        }
        if (role !== link.board_role) {
        if (link.recipient_mode === "all_students" && role === "teacher" && link.source === "auto_student") {
          await snapshotDeckToPersonalForUser(trx, link.deck_id, link.title, userId, now);
          await trx
            .deleteFrom("deck_members")
            .where("deck_id", "=", link.deck_id)
            .where("user_id", "=", userId)
            .execute();
        } else {
          await trx
            .updateTable("deck_members")
            .set({ board_role: role, updated_at: now })
            .where("deck_id", "=", link.deck_id)
            .where("user_id", "=", userId)
            .execute();
        }
      }
      }
    }

    // 2. Boards where user is student -> ensure linked to all_students decks
    const studentBoardIds = boards.filter((b) => b.role === "student").map((b) => b.boardId);
    if (studentBoardIds.length > 0) {
      const autoDecks = await trx
        .selectFrom("decks")
        .select(["id"])
        .where("kind", "=", "board")
        .where("deleted_at", "is", null)
        .where("recipient_mode", "=", "all_students")
        .where("board_id", "in", studentBoardIds)
        .execute();

      for (const d of autoDecks) {
        await trx
          .insertInto("deck_members")
          .values({
            deck_id: d.id,
            user_id: userId,
            board_role: "student",
            source: "auto_student",
            included: true,
            created_at: now,
            updated_at: now,
          })
          .onConflict((oc) => oc.columns(["deck_id", "user_id"]).doNothing())
          .execute();
      }
    }
  });
}

async function snapshotDeckToPersonalForUser(
  trx: Trx,
  sourceDeckId: string,
  sourceTitle: string,
  userId: string,
  now: number,
  sourceLanguage = "en-US",
): Promise<string | null> {
  const sourceCards = await trx
    .selectFrom("cards")
    .selectAll()
    .where("deck_id", "=", sourceDeckId)
    .where("deleted_at", "is", null)
    .orderBy("position", "asc")
    .orderBy("created_at", "asc")
    .execute();

  if (sourceCards.length === 0) return null;

  const newDeckId = newId();
  await trx
    .insertInto("decks")
    .values({
      id: newDeckId,
      kind: "personal",
      owner_id: userId,
      title: sourceTitle,
      description: "",
      language: sourceLanguage || "en-US",
      srs_settings: null,
      source_deck_id: sourceDeckId,
      board_id: null,
      board_title: "",
      widget_element_id: null,
      recipient_mode: "custom",
      created_at: now,
      updated_at: now,
      deleted_at: null,
    })
    .execute();

  const existingProgress = await trx
    .selectFrom("card_progress")
    .selectAll()
    .where("user_id", "=", userId)
    .where(
      "card_id",
      "in",
      sourceCards.map((c) => c.id),
    )
    .execute();
  const progressByCardId = new Map(existingProgress.map((p) => [p.card_id, p]));

  for (let i = 0; i < sourceCards.length; i += 1) {
    const src = sourceCards[i]!;
    const newCardId = newId();
    await trx
      .insertInto("cards")
      .values({
        id: newCardId,
        deck_id: newDeckId,
        front: src.front,
        back: src.back,
        example: src.example,
        created_by: userId,
        position: i,
        created_at: now,
        updated_at: now,
        deleted_at: null,
      })
      .execute();

    const prevProg = progressByCardId.get(src.id);
    if (prevProg) {
      await trx
        .insertInto("card_progress")
        .values({
          user_id: userId,
          card_id: newCardId,
          state: prevProg.state,
          due_at: prevProg.due_at,
          interval_days: prevProg.interval_days,
          ease_factor: prevProg.ease_factor,
          reps: prevProg.reps,
          lapses: prevProg.lapses,
          easy_streak: prevProg.easy_streak,
          learned: prevProg.learned,
          last_reviewed_at: prevProg.last_reviewed_at,
          updated_at: now,
        })
        .execute();
    }
  }
  return newDeckId;
}

async function resolveDeckAccess(
  userId: string,
  deckId: string,
  trx: Trx = db,
): Promise<{
  deck: DeckRow;
  canRead: boolean;
  canEdit: boolean;
  isOwner: boolean;
  accessRole: DeckAccessRole;
}> {
  const deck = await trx
    .selectFrom("decks")
    .selectAll()
    .where("id", "=", deckId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();

  if (!deck) throw new ApiError("not_found");

  if (deck.kind === "personal" && deck.owner_id === userId) {
    return { deck, canRead: true, canEdit: true, isOwner: true, accessRole: "owner" };
  }

  const membership = await trx
    .selectFrom("deck_members")
    .selectAll()
    .where("deck_id", "=", deckId)
    .where("user_id", "=", userId)
    .where("included", "=", true)
    .executeTakeFirst();

  if (!membership) {
    return { deck, canRead: false, canEdit: false, isOwner: false, accessRole: "viewer" };
  }

  if (deck.kind === "personal") {
    const role: DeckAccessRole = membership.share_role === "editor" ? "editor" : "viewer";
    return {
      deck,
      canRead: true,
      canEdit: role === "editor",
      isOwner: false,
      accessRole: role,
    };
  }

  const boardAccessRole: DeckAccessRole = membership.board_role === "teacher" ? "editor" : "viewer";
  return {
    deck,
    canRead: true,
    canEdit: membership.board_role === "teacher",
    isOwner: false,
    accessRole: boardAccessRole,
  };
}

export async function listUserDecks(userId: string, opts?: { reconcile?: boolean }): Promise<DeckPublic[]> {
  if (opts?.reconcile !== false) {
    await reconcileUserBoards(userId).catch(() => undefined);
  }
  const now = Date.now();

  const personalDecks = await db
    .selectFrom("decks")
    .selectAll()
    .where("kind", "=", "personal")
    .where("owner_id", "=", userId)
    .where("deleted_at", "is", null)
    .execute();

  const memberLinks = await db
    .selectFrom("deck_members as dm")
    .innerJoin("decks as d", "d.id", "dm.deck_id")
    .selectAll("d")
    .select(["dm.board_role", "dm.share_role"])
    .where("dm.user_id", "=", userId)
    .where("dm.included", "=", true)
    .where("d.deleted_at", "is", null)
    .where((eb) => eb.or([eb("d.kind", "=", "board"), eb("d.owner_id", "!=", userId)]))
    .execute();

  const allDeckRows: DeckRow[] = [...personalDecks, ...memberLinks];
  const allIds = allDeckRows.map((d) => d.id);
  const [stats, summaries] = await Promise.all([
    deckStatsForUser(userId, allIds, now),
    buildDeckMemberSummaries(allDeckRows),
  ]);

  const result: DeckPublic[] = [];
  for (const d of personalDecks) {
    const s = stats.get(d.id) ?? { cardCount: 0, dueCount: 0 };
    const sum = summaries.get(d.id) ?? { memberCount: 1, membersPreview: [] };
    result.push(
      toDeckPublic(d, {
        canEdit: true,
        isOwner: true,
        accessRole: "owner",
        memberCount: sum.memberCount,
        membersPreview: sum.membersPreview,
        ...s,
      }),
    );
  }
  for (const d of memberLinks) {
    const s = stats.get(d.id) ?? { cardCount: 0, dueCount: 0 };
    const sum = summaries.get(d.id) ?? { memberCount: 1, membersPreview: [] };
    const role: DeckAccessRole =
      d.kind === "personal"
        ? d.share_role === "editor"
          ? "editor"
          : "viewer"
        : d.board_role === "teacher"
          ? "editor"
          : "viewer";
    result.push(
      toDeckPublic(d, {
        canEdit: role === "editor",
        isOwner: false,
        accessRole: role,
        memberCount: sum.memberCount,
        membersPreview: sum.membersPreview,
        ...s,
      }),
    );
  }
  result.sort((a, b) => b.updatedAt - a.updatedAt);
  return result;
}

export async function getUserDeckWithCards(
  userId: string,
  deckId: string,
): Promise<{ deck: DeckPublic; cards: CardPublic[] }> {
  const { deck, canRead, canEdit, isOwner, accessRole } = await resolveDeckAccess(userId, deckId);
  if (!canRead) throw new ApiError("forbidden");
  const summaries = await buildDeckMemberSummaries([deck]);
  const sum = summaries.get(deck.id) ?? { memberCount: 1, membersPreview: [] };

  const now = Date.now();
  const rows = await db
    .selectFrom("cards as c")
    .leftJoin("card_progress as p", (join) =>
      join.onRef("p.card_id", "=", "c.id").on("p.user_id", "=", userId),
    )
    .selectAll("c")
    .select([
      "p.state as p_state",
      "p.due_at as p_due_at",
      "p.interval_days as p_interval_days",
      "p.ease_factor as p_ease_factor",
      "p.reps as p_reps",
      "p.lapses as p_lapses",
      "p.easy_streak as p_easy_streak",
      "p.learned as p_learned",
      "p.last_reviewed_at as p_last_reviewed_at",
      "p.updated_at as p_updated_at",
    ])
    .where("c.deck_id", "=", deckId)
    .where("c.deleted_at", "is", null)
    .orderBy("c.position", "asc")
    .orderBy("c.created_at", "asc")
    .execute();

  let dueCount = 0;
  const cards = rows.map((r) => {
    const hasProgress = r.p_state !== null;
    if (!Boolean(r.p_learned) && (!hasProgress || (r.p_due_at ?? 0) <= now)) dueCount += 1;
    const progress = hasProgress
      ? toProgressPublic({
          state: r.p_state!,
          due_at: r.p_due_at!,
          interval_days: r.p_interval_days!,
          ease_factor: r.p_ease_factor!,
          reps: r.p_reps!,
          lapses: r.p_lapses!,
          easy_streak: r.p_easy_streak ?? 0,
          learned: Boolean(r.p_learned),
          last_reviewed_at: r.p_last_reviewed_at,
          updated_at: r.p_updated_at!,
        })
      : null;
    return toCardPublic(r, progress);
  });

  return {
    deck: toDeckPublic(deck, {
      canEdit,
      isOwner,
      accessRole,
      memberCount: sum.memberCount,
      membersPreview: sum.membersPreview,
      cardCount: cards.length,
      dueCount,
    }),
    cards,
  };
}

export async function createPersonalDeck(
  userId: string,
  input: {
    id?: string;
    title: string;
    description?: string;
    language?: string;
    srsSettings?: Partial<SrsSettings>;
    cards?: Array<{ id?: string; front: string; back: string; example?: string }>;
  },
): Promise<{ deck: DeckPublic; cards: CardPublic[] }> {
  const title = input.title.trim();
  if (title === "") throw new ApiError("validation_error", "Deck title is required");
  const now = Date.now();
  const deckId = input.id?.trim() || newId();

  return withTransaction(async (trx) => {
    const existing = await trx.selectFrom("decks").select(["id", "owner_id"]).where("id", "=", deckId).executeTakeFirst();
    if (existing) {
      if (existing.owner_id !== userId) throw new ApiError("forbidden");
      throw new ApiError("conflict", "Deck already exists");
    }

    const row: DeckRow = {
      id: deckId,
      kind: "personal",
      owner_id: userId,
      title: title.slice(0, 120),
      description: (input.description ?? "").trim().slice(0, 500),
      language: (input.language ?? "en-US").trim().slice(0, 20) || "en-US",
      srs_settings: input.srsSettings ? normalizeSrsSettings(input.srsSettings) : null,
      source_deck_id: null,
      board_id: null,
      board_title: "",
      widget_element_id: null,
      recipient_mode: "custom",
      created_at: now,
      updated_at: now,
      deleted_at: null,
    };
    await trx.insertInto("decks").values(row).execute();

    const cards: CardPublic[] = [];
    const seenFronts = new Set<string>();
    const list = input.cards ?? [];
    for (let i = 0; i < list.length; i += 1) {
      const item = list[i]!;
      const front = item.front.trim();
      const back = item.back.trim();
      if (front === "" || back === "") continue;
      const normalizedFront = normalizeCardFront(front);
      if (seenFronts.has(normalizedFront)) continue;
      seenFronts.add(normalizedFront);
      const cardRow: CardRow = {
        id: item.id?.trim() || newId(),
        deck_id: deckId,
        front: front.slice(0, 500),
        back: back.slice(0, 500),
        example: (item.example ?? "").trim().slice(0, 1000),
        created_by: userId,
        position: cards.length,
        created_at: now,
        updated_at: now,
        deleted_at: null,
      };
      await trx.insertInto("cards").values(cardRow).execute();
      cards.push(toCardPublic(cardRow, null));
    }

    return {
      deck: toDeckPublic(row, { canEdit: true, cardCount: cards.length, dueCount: cards.length }),
      cards,
    };
  });
}

export async function updateDeckMeta(
  userId: string,
  deckId: string,
  patch: { title?: string; description?: string; language?: string; srsSettings?: Partial<SrsSettings> },
): Promise<DeckPublic> {
  const { deck, canEdit, isOwner, accessRole } = await resolveDeckAccess(userId, deckId);
  if (!canEdit) throw new ApiError("forbidden");

  const now = Date.now();
  const title = patch.title !== undefined ? patch.title.trim().slice(0, 120) : deck.title;
  if (title === "") throw new ApiError("validation_error", "Deck title cannot be empty");
  const description = patch.description !== undefined ? patch.description.trim().slice(0, 500) : deck.description;
  const language = patch.language !== undefined ? patch.language.trim().slice(0, 20) || deck.language : deck.language;
  const srsSettings = patch.srsSettings !== undefined ? normalizeSrsSettings({ ...normalizeSrsSettings(deck.srs_settings), ...patch.srsSettings }) : deck.srs_settings;

  const updated = await db
    .updateTable("decks")
    .set({ title, description, language, srs_settings: srsSettings ? (JSON.stringify(srsSettings) as unknown as SrsSettings) : null, updated_at: now })
    .where("id", "=", deckId)
    .returningAll()
    .executeTakeFirstOrThrow();

  const [statsMap, summaries] = await Promise.all([
    deckStatsForUser(userId, [deckId], now),
    buildDeckMemberSummaries([updated]),
  ]);
  const stats = statsMap.get(deckId) ?? { cardCount: 0, dueCount: 0 };
  const sum = summaries.get(deckId) ?? { memberCount: 1, membersPreview: [] };
  return toDeckPublic(updated, {
    canEdit: true,
    isOwner,
    accessRole,
    memberCount: sum.memberCount,
    membersPreview: sum.membersPreview,
    ...stats,
  });
}

async function unsubscribeFromBoardDeck(trx: Trx, userId: string, deckId: string, now: number): Promise<boolean> {
  const res = await trx
    .updateTable("deck_members")
    .set({ included: false, source: "manual", updated_at: now })
    .where("deck_id", "=", deckId)
    .where("user_id", "=", userId)
    .where("included", "=", true)
    .executeTakeFirst();
  return Number(res.numUpdatedRows ?? 0) > 0;
}

export async function deletePersonalDeck(userId: string, deckId: string): Promise<void> {
  const deck = await db
    .selectFrom("decks")
    .selectAll()
    .where("id", "=", deckId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!deck) throw new ApiError("not_found");

  const now = Date.now();
  if (deck.kind === "board" || deck.owner_id !== userId) {
    const removed = await unsubscribeFromBoardDeck(db, userId, deckId, now);
    if (!removed) throw new ApiError("forbidden");
    return;
  }

  await db.updateTable("decks").set({ deleted_at: now, updated_at: now }).where("id", "=", deckId).execute();
}

export async function copyDeckToPersonal(
  userId: string,
  sourceDeckId: string,
  opts?: { id?: string; title?: string },
): Promise<{ deck: DeckPublic; cards: CardPublic[] }> {
  const { deck, canRead } = await resolveDeckAccess(userId, sourceDeckId);
  if (!canRead) throw new ApiError("forbidden");

  const now = Date.now();
  const copyTitle = opts?.title?.trim() || `${deck.title} (Personal)`;
  const newDeckId = opts?.id?.trim() || newId();

  await withTransaction(async (trx) => {
    const sourceCards = await trx
      .selectFrom("cards")
      .selectAll()
      .where("deck_id", "=", sourceDeckId)
      .where("deleted_at", "is", null)
      .orderBy("position", "asc")
      .orderBy("created_at", "asc")
      .execute();

    await trx
      .insertInto("decks")
      .values({
        id: newDeckId,
        kind: "personal",
        owner_id: userId,
        title: copyTitle.slice(0, 120),
        description: deck.description,
        language: deck.language,
        srs_settings: deck.srs_settings,
        source_deck_id: deck.id,
        board_id: null,
        board_title: "",
        widget_element_id: null,
        recipient_mode: "custom",
        created_at: now,
        updated_at: now,
        deleted_at: null,
      })
      .execute();

    if (sourceCards.length > 0) {
      const existingProgress = await trx
        .selectFrom("card_progress")
        .selectAll()
        .where("user_id", "=", userId)
        .where(
          "card_id",
          "in",
          sourceCards.map((c) => c.id),
        )
        .execute();
      const progMap = new Map(existingProgress.map((p) => [p.card_id, p]));

      for (let i = 0; i < sourceCards.length; i += 1) {
        const src = sourceCards[i]!;
        const newCardId = newId();
        await trx
          .insertInto("cards")
          .values({
            id: newCardId,
            deck_id: newDeckId,
            front: src.front,
            back: src.back,
            example: src.example,
            created_by: userId,
            position: i,
            created_at: now,
            updated_at: now,
            deleted_at: null,
          })
          .execute();
        const prog = progMap.get(src.id);
        if (prog) {
          await trx
            .insertInto("card_progress")
            .values({
              user_id: userId,
              card_id: newCardId,
              state: prog.state,
              due_at: prog.due_at,
              interval_days: prog.interval_days,
              ease_factor: prog.ease_factor,
              reps: prog.reps,
              lapses: prog.lapses,
              easy_streak: prog.easy_streak,
              learned: prog.learned,
              last_reviewed_at: prog.last_reviewed_at,
              updated_at: now,
            })
            .execute();
        }
      }
    }
  });

  return getUserDeckWithCards(userId, newDeckId);
}

export async function addCardToUserDeck(
  userId: string,
  deckId: string,
  input: { id?: string; front: string; back: string; example?: string },
): Promise<CardPublic> {
  const { canEdit } = await resolveDeckAccess(userId, deckId);
  if (!canEdit) throw new ApiError("forbidden");
  return insertCardRecord(deckId, userId, input);
}

export async function updateUserCard(
  userId: string,
  cardId: string,
  patch: { front?: string; back?: string; example?: string },
): Promise<CardPublic> {
  const card = await db
    .selectFrom("cards")
    .selectAll()
    .where("id", "=", cardId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!card) throw new ApiError("not_found");

  const { canEdit } = await resolveDeckAccess(userId, card.deck_id);
  if (!canEdit) throw new ApiError("forbidden");

  return updateCardRecord(card, patch);
}

export async function deleteUserCard(userId: string, cardId: string): Promise<void> {
  const card = await db
    .selectFrom("cards")
    .selectAll()
    .where("id", "=", cardId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!card) throw new ApiError("not_found");

  const { canEdit } = await resolveDeckAccess(userId, card.deck_id);
  if (!canEdit) throw new ApiError("forbidden");

  const now = Date.now();
  await withTransaction(async (trx) => {
    await trx.updateTable("cards").set({ deleted_at: now, updated_at: now }).where("id", "=", cardId).execute();
    await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", card.deck_id).execute();
  });
}

async function insertCardRecord(
  deckId: string,
  actorId: string,
  input: { id?: string; front: string; back: string; example?: string },
): Promise<CardPublic> {
  const front = input.front.trim();
  const back = input.back.trim();
  if (front === "" || back === "") {
    throw new ApiError("validation_error", "Word and translation are required");
  }
  const now = Date.now();
  const cardId = input.id?.trim() || newId();

  return withTransaction(async (trx) => {
    const duplicate = await findDuplicateCardByFront(trx, deckId, normalizeCardFront(front));
    if (duplicate) {
      throw new ApiError("conflict", "This word is already in the Deck");
    }

    const maxPosRow = await trx
      .selectFrom("cards")
      .select((eb) => eb.fn.max<number>("position").as("max_pos"))
      .where("deck_id", "=", deckId)
      .where("deleted_at", "is", null)
      .executeTakeFirst();
    const position = (maxPosRow?.max_pos ?? -1) + 1;

    const card: CardRow = {
      id: cardId,
      deck_id: deckId,
      front: front.slice(0, 500),
      back: back.slice(0, 500),
      example: (input.example ?? "").trim().slice(0, 1000),
      created_by: actorId,
      position,
      created_at: now,
      updated_at: now,
      deleted_at: null,
    };
    await trx.insertInto("cards").values(card).execute();
    await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", deckId).execute();
    return toCardPublic(card, null);
  });
}

async function updateCardRecord(
  card: CardRow,
  patch: { front?: string; back?: string; example?: string },
): Promise<CardPublic> {
  const front = patch.front !== undefined ? patch.front.trim().slice(0, 500) : card.front;
  const back = patch.back !== undefined ? patch.back.trim().slice(0, 500) : card.back;
  if (front === "" || back === "") {
    throw new ApiError("validation_error", "Word and translation cannot be empty");
  }
  const example = patch.example !== undefined ? patch.example.trim().slice(0, 1000) : card.example;
  const now = Date.now();

  const updated = await withTransaction(async (trx) => {
    if (patch.front !== undefined) {
      const duplicate = await findDuplicateCardByFront(trx, card.deck_id, normalizeCardFront(front), card.id);
      if (duplicate) {
        throw new ApiError("conflict", "This word is already in the Deck");
      }
    }

    const row = await trx
      .updateTable("cards")
      .set({ front, back, example, updated_at: now })
      .where("id", "=", card.id)
      .returningAll()
      .executeTakeFirstOrThrow();
    await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", card.deck_id).execute();
    return row;
  });
  return toCardPublic(updated, null);
}

// ---------------------------------------------------------------------------
// SRS Review & Offline Sync
// ---------------------------------------------------------------------------

export async function submitReviews(
  userId: string,
  reviews: readonly ReviewLogInput[],
): Promise<{ applied: number; progress: Record<string, CardProgressPublic> }> {
  if (reviews.length === 0) return { applied: 0, progress: {} };

  const sorted = [...reviews].sort((a, b) => a.reviewedAt - b.reviewedAt);
  const cardIds = Array.from(new Set(sorted.map((r) => r.cardId)));
  const updatedProgress: Record<string, CardProgressPublic> = {};
  let applied = 0;

  await withTransaction(async (trx) => {
    // Only allow reviewing cards the user actually has read access to
    const readableCards = await trx
      .selectFrom("cards as c")
      .innerJoin("decks as d", "d.id", "c.deck_id")
      .leftJoin("deck_members as dm", (join) =>
        join.onRef("dm.deck_id", "=", "d.id").on("dm.user_id", "=", userId).on("dm.included", "=", true),
      )
      .select(["c.id", "d.srs_settings"])
      .where("c.id", "in", cardIds)
      .where("c.deleted_at", "is", null)
      .where("d.deleted_at", "is", null)
      .where((eb) =>
        eb.or([
          eb.and([eb("d.kind", "=", "personal"), eb("d.owner_id", "=", userId)]),
          eb("dm.user_id", "is not", null),
        ]),
      )
      .execute();

    const allowedCardSettings = new Map(readableCards.map((c) => [c.id, normalizeSrsSettings(c.srs_settings)]));
    const existingProgRows = await trx
      .selectFrom("card_progress")
      .selectAll()
      .where("user_id", "=", userId)
      .where("card_id", "in", cardIds)
      .execute();
    const progMap = new Map(existingProgRows.map((p) => [p.card_id, toProgressPublic(p)]));

    for (const review of sorted) {
      const deckSettings = allowedCardSettings.get(review.cardId);
      if (!deckSettings) continue;

      const inserted = await trx
        .insertInto("review_logs")
        .values({
          id: review.id,
          user_id: userId,
          card_id: review.cardId,
          rating: review.rating,
          reviewed_at: review.reviewedAt,
          interval_days: 0,
          ease_factor: 2.5,
        })
        .onConflict((oc) => oc.column("id").doNothing())
        .returning("id")
        .executeTakeFirst();

      if (!inserted) continue;
      applied += 1;

      const prev = progMap.get(review.cardId) ?? null;
      if (prev && prev.lastReviewedAt !== null && review.reviewedAt < prev.lastReviewedAt) {
        continue;
      }

      const next = computeNextReview(prev, review.rating as ReviewRating, review.reviewedAt, deckSettings);
      const nextPublic: CardProgressPublic = { ...next, updatedAt: Date.now() };
      progMap.set(review.cardId, nextPublic);
      updatedProgress[review.cardId] = nextPublic;

      await trx
        .updateTable("review_logs")
        .set({ interval_days: next.intervalDays, ease_factor: next.easeFactor })
        .where("id", "=", review.id)
        .execute();

      await trx
        .insertInto("card_progress")
        .values({
          user_id: userId,
          card_id: review.cardId,
          state: next.state,
          due_at: next.dueAt,
          interval_days: next.intervalDays,
          ease_factor: next.easeFactor,
          reps: next.reps,
          lapses: next.lapses,
          easy_streak: next.easyStreak,
          learned: next.learned,
          last_reviewed_at: next.lastReviewedAt,
          updated_at: nextPublic.updatedAt,
        })
        .onConflict((oc) =>
          oc.columns(["user_id", "card_id"]).doUpdateSet({
            state: next.state,
            due_at: next.dueAt,
            interval_days: next.intervalDays,
            ease_factor: next.easeFactor,
            reps: next.reps,
            lapses: next.lapses,
            easy_streak: next.easyStreak,
            learned: next.learned,
            last_reviewed_at: next.lastReviewedAt,
            updated_at: nextPublic.updatedAt,
          }),
        )
        .execute();
    }
  });

  return { applied, progress: updatedProgress };
}

export async function pullSyncState(userId: string, sinceMs: number): Promise<{
  serverTime: number;
  decks: DeckPublic[];
  deletedDeckIds: string[];
  cards: CardPublic[];
  deletedCardIds: string[];
}> {
  await reconcileUserBoards(userId).catch(() => undefined);
  const serverTime = Date.now();
  const decks = await listUserDecks(userId, { reconcile: false });
  const visibleDeckIds = decks.map((d) => d.id);

  const deletedDeckRows =
    sinceMs > 0
      ? await db
          .selectFrom("decks as d")
          .leftJoin("deck_members as dm", (join) =>
            join.onRef("dm.deck_id", "=", "d.id").on("dm.user_id", "=", userId),
          )
          .select("d.id")
          .where((eb) =>
            eb.or([
              eb.and([eb("d.owner_id", "=", userId), eb("d.deleted_at", ">", sinceMs)]),
              eb.and([eb("dm.user_id", "is not", null), eb("d.deleted_at", ">", sinceMs)]),
              eb.and([
                eb("dm.user_id", "is not", null),
                eb("dm.included", "=", false),
                eb("dm.updated_at", ">", sinceMs),
              ]),
            ]),
          )
          .execute()
      : [];

  if (visibleDeckIds.length === 0) {
    return {
      serverTime,
      decks,
      deletedDeckIds: deletedDeckRows.map((r) => r.id),
      cards: [],
      deletedCardIds: [],
    };
  }

  let cardQuery = db
    .selectFrom("cards as c")
    .leftJoin("card_progress as p", (join) =>
      join.onRef("p.card_id", "=", "c.id").on("p.user_id", "=", userId),
    )
    .selectAll("c")
    .select([
      "p.state as p_state",
      "p.due_at as p_due_at",
      "p.interval_days as p_interval_days",
      "p.ease_factor as p_ease_factor",
      "p.reps as p_reps",
      "p.lapses as p_lapses",
      "p.easy_streak as p_easy_streak",
      "p.learned as p_learned",
      "p.last_reviewed_at as p_last_reviewed_at",
      "p.updated_at as p_updated_at",
    ])
    .where("c.deck_id", "in", visibleDeckIds)
    .where("c.deleted_at", "is", null);

  if (sinceMs > 0) {
    cardQuery = cardQuery.where((eb) =>
      eb.or([eb("c.updated_at", ">", sinceMs), eb("p.updated_at", ">", sinceMs)]),
    );
  }

  const cardRows = await cardQuery.orderBy("c.position", "asc").orderBy("c.created_at", "asc").execute();
  const cards = cardRows.map((r) => {
    const progress =
      r.p_state !== null
        ? toProgressPublic({
            state: r.p_state,
            due_at: r.p_due_at!,
            interval_days: r.p_interval_days!,
            ease_factor: r.p_ease_factor!,
            reps: r.p_reps!,
            lapses: r.p_lapses!,
            easy_streak: r.p_easy_streak ?? 0,
            learned: Boolean(r.p_learned),
            last_reviewed_at: r.p_last_reviewed_at,
            updated_at: r.p_updated_at!,
          })
        : null;
    return toCardPublic(r, progress);
  });

  const deletedCardRows =
    sinceMs > 0
      ? await db
          .selectFrom("cards")
          .select("id")
          .where("deck_id", "in", visibleDeckIds)
          .where("deleted_at", ">", sinceMs)
          .execute()
      : [];

  return {
    serverTime,
    decks,
    deletedDeckIds: deletedDeckRows.map((r) => r.id),
    cards,
    deletedCardIds: deletedCardRows.map((r) => r.id),
  };
}

export async function pushSyncMutations(
  userId: string,
  payload: {
    upsertDecks?: Array<{ id: string; title: string; description?: string; language?: string; srsSettings?: Partial<SrsSettings>; updatedAt: number }>;
    deleteDeckIds?: string[];
    upsertCards?: Array<{
      id: string;
      deckId: string;
      front: string;
      back: string;
      example?: string;
      position?: number;
      updatedAt: number;
    }>;
    deleteCardIds?: string[];
    reviews?: ReviewLogInput[];
    setLearned?: Array<{ cardId: string; learned: boolean; updatedAt: number }>;
  },
): Promise<{ serverTime: number }> {
  const now = Date.now();

  await withTransaction(async (trx) => {
    for (const d of payload.upsertDecks ?? []) {
      const title = d.title.trim().slice(0, 120);
      if (title === "") continue;
      const existing = await trx.selectFrom("decks").selectAll().where("id", "=", d.id).executeTakeFirst();
      if (!existing) {
        await trx
          .insertInto("decks")
          .values({
            id: d.id,
            kind: "personal",
            owner_id: userId,
            title,
            description: (d.description ?? "").trim().slice(0, 500),
            language: (d.language ?? "en-US").trim().slice(0, 20) || "en-US",
            srs_settings: d.srsSettings ? (JSON.stringify(normalizeSrsSettings(d.srsSettings)) as unknown as SrsSettings) : null,
            source_deck_id: null,
            board_id: null,
            board_title: "",
            widget_element_id: null,
            recipient_mode: "custom",
            created_at: d.updatedAt || now,
            updated_at: now,
            deleted_at: null,
          })
          .execute();
      } else if (existing.kind === "personal" && existing.deleted_at === null) {
        const access = await resolveDeckAccess(userId, d.id, trx).catch(() => null);
        if (access?.canEdit) {
          await trx
            .updateTable("decks")
            .set({
              title,
              description: (d.description ?? existing.description).trim().slice(0, 500),
              language: (d.language ?? existing.language).trim().slice(0, 20) || existing.language,
              srs_settings: d.srsSettings ? (JSON.stringify(normalizeSrsSettings(d.srsSettings)) as unknown as SrsSettings) : existing.srs_settings,
              updated_at: now,
            })
            .where("id", "=", d.id)
            .execute();
        }
      }
    }

    for (const deckId of payload.deleteDeckIds ?? []) {
      const target = await trx
        .selectFrom("decks")
        .select(["id", "kind", "owner_id"])
        .where("id", "=", deckId)
        .where("deleted_at", "is", null)
        .executeTakeFirst();
      if (!target) continue;
      if (target.kind === "board" || target.owner_id !== userId) {
        await unsubscribeFromBoardDeck(trx, userId, deckId, now);
      } else if (target.owner_id === userId) {
        await trx
          .updateTable("decks")
          .set({ deleted_at: now, updated_at: now })
          .where("id", "=", deckId)
          .execute();
      }
    }

    for (const c of payload.upsertCards ?? []) {
      const front = c.front.trim().slice(0, 500);
      const back = c.back.trim().slice(0, 500);
      if (front === "" || back === "") continue;
      const access = await resolveDeckAccess(userId, c.deckId, trx).catch(() => null);
      if (!access || !access.canEdit) continue;

      const existing = await trx.selectFrom("cards").selectAll().where("id", "=", c.id).executeTakeFirst();
      if (!existing) {
        const duplicate = await findDuplicateCardByFront(trx, c.deckId, normalizeCardFront(front));
        if (duplicate) continue;
        await trx
          .insertInto("cards")
          .values({
            id: c.id,
            deck_id: c.deckId,
            front,
            back,
            example: (c.example ?? "").trim().slice(0, 1000),
            created_by: userId,
            position: c.position ?? 0,
            created_at: c.updatedAt || now,
            updated_at: now,
            deleted_at: null,
          })
          .execute();
      } else if (existing.deck_id === c.deckId && existing.deleted_at === null) {
        const duplicate = await findDuplicateCardByFront(trx, c.deckId, normalizeCardFront(front), c.id);
        await trx
          .updateTable("cards")
          .set({
            front: duplicate ? existing.front : front,
            back,
            example: (c.example ?? existing.example).trim().slice(0, 1000),
            position: c.position ?? existing.position,
            updated_at: now,
          })
          .where("id", "=", c.id)
          .execute();
      }
      await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", c.deckId).execute();
    }

    for (const cardId of payload.deleteCardIds ?? []) {
      const card = await trx
        .selectFrom("cards")
        .selectAll()
        .where("id", "=", cardId)
        .where("deleted_at", "is", null)
        .executeTakeFirst();
      if (!card) continue;
      const access = await resolveDeckAccess(userId, card.deck_id, trx).catch(() => null);
      if (!access || !access.canEdit) continue;
      await trx.updateTable("cards").set({ deleted_at: now, updated_at: now }).where("id", "=", cardId).execute();
      await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", card.deck_id).execute();
    }
  });

  if (payload.reviews && payload.reviews.length > 0) {
    await submitReviews(userId, payload.reviews);
  }
  for (const item of payload.setLearned ?? []) {
    await setCardLearnedState(userId, item.cardId, item.learned).catch(() => undefined);
  }

  return { serverTime: Date.now() };
}

// ---------------------------------------------------------------------------
// Internal Board Widget API (called by brdysch server)
// ---------------------------------------------------------------------------

async function buildBoardDeckView(
  deck: DeckRow,
  boardMembers: readonly BoardMemberInput[],
): Promise<{
  deck: DeckPublic;
  cards: CardPublic[];
  recipients: DeckRecipient[];
}> {
  const cardRows = await db
    .selectFrom("cards")
    .selectAll()
    .where("deck_id", "=", deck.id)
    .where("deleted_at", "is", null)
    .orderBy("position", "asc")
    .orderBy("created_at", "asc")
    .execute();

  const memberRows = await db.selectFrom("deck_members").selectAll().where("deck_id", "=", deck.id).execute();
  const memberState = new Map(memberRows.map((m) => [m.user_id, m]));

  const ids = boardMembers.map((m) => m.userId);
  const idUsers = await fetchIdUsersBatch(ids).catch(() => new Map());

  const recipients: DeckRecipient[] = boardMembers.map((bm) => {
    const state = memberState.get(bm.userId);
    const idUser = idUsers.get(bm.userId);
    const included = state ? state.included : deck.recipient_mode === "all_students" && bm.role === "student";
    return {
      userId: bm.userId,
      name: idUser?.name ?? "Board user",
      email: idUser?.email ?? "",
      avatarUrl: idUser?.avatarUrl ?? null,
      boardRole: bm.role,
      source: state?.source ?? (bm.role === "student" ? "auto_student" : "manual"),
      included,
    };
  });

  const cards = cardRows.map((c) => toCardPublic(c, null));
  return {
    deck: toDeckPublic(deck, { canEdit: true, cardCount: cards.length, dueCount: cards.length }),
    cards,
    recipients,
  };
}

export async function ensureBoardDeck(input: {
  boardId: string;
  widgetElementId: string;
  title: string;
  boardTitle?: string;
  language?: string;
  createdBy: string;
  members: readonly BoardMemberInput[];
}) {
  const now = Date.now();
  const title = input.title.trim() || "Board vocabulary";

  const deck = await withTransaction(async (trx) => {
    let existing = await trx
      .selectFrom("decks")
      .selectAll()
      .where("board_id", "=", input.boardId)
      .where("widget_element_id", "=", input.widgetElementId)
      .where("kind", "=", "board")
      .where("deleted_at", "is", null)
      .executeTakeFirst();

    if (!existing) {
      const id = newId();
      await trx
        .insertInto("decks")
        .values({
          id,
          kind: "board",
          owner_id: input.createdBy,
          title: title.slice(0, 120),
          description: "",
          language: (input.language ?? "en-US").trim().slice(0, 20) || "en-US",
          srs_settings: null,
          source_deck_id: null,
          board_id: input.boardId,
          board_title: (input.boardTitle ?? "").trim().slice(0, 120),
          widget_element_id: input.widgetElementId,
          recipient_mode: "all_students",
          created_at: now,
          updated_at: now,
          deleted_at: null,
        })
        .onConflict((oc) => oc.doNothing())
        .execute();

      existing = await trx
        .selectFrom("decks")
        .selectAll()
        .where("board_id", "=", input.boardId)
        .where("widget_element_id", "=", input.widgetElementId)
        .where("kind", "=", "board")
        .where("deleted_at", "is", null)
        .executeTakeFirstOrThrow();
    }

    const nextBoardTitle = (input.boardTitle ?? "").trim().slice(0, 120);
    if (nextBoardTitle !== "" && existing.board_title !== nextBoardTitle) {
      existing = await trx
        .updateTable("decks")
        .set({ board_title: nextBoardTitle, updated_at: now })
        .where("id", "=", existing.id)
        .returningAll()
        .executeTakeFirstOrThrow();
    }
    await reconcileDeckRecipientsInTrx(trx, existing, input.members, now);
    return existing;
  });

  return buildBoardDeckView(deck, input.members);
}

async function reconcileDeckRecipientsInTrx(
  trx: Trx,
  deck: DeckRow,
  boardMembers: readonly BoardMemberInput[],
  now: number,
): Promise<void> {
  const boardMemberById = new Map(boardMembers.map((m) => [m.userId, m]));
  const existingRows = await trx.selectFrom("deck_members").selectAll().where("deck_id", "=", deck.id).execute();

  // Remove users who left the board (snapshotting to personal copy first)
  for (const row of existingRows) {
    const bm = boardMemberById.get(row.user_id);
    if (!bm) {
      if (row.included) {
        await snapshotDeckToPersonalForUser(trx, deck.id, deck.title, row.user_id, now);
      }
      await trx
        .deleteFrom("deck_members")
        .where("deck_id", "=", deck.id)
        .where("user_id", "=", row.user_id)
        .execute();
      continue;
    }

    if (bm.role !== row.board_role) {
      if (deck.recipient_mode === "all_students" && bm.role === "teacher" && row.source === "auto_student") {
        if (row.included) {
          await snapshotDeckToPersonalForUser(trx, deck.id, deck.title, row.user_id, now);
        }
        await trx
          .deleteFrom("deck_members")
          .where("deck_id", "=", deck.id)
          .where("user_id", "=", row.user_id)
          .execute();
      } else {
        await trx
          .updateTable("deck_members")
          .set({ board_role: bm.role, updated_at: now })
          .where("deck_id", "=", deck.id)
          .where("user_id", "=", row.user_id)
          .execute();
      }
    }
  }

  // Ensure new students are auto-added in all_students mode
  if (deck.recipient_mode === "all_students") {
    for (const bm of boardMembers) {
      if (bm.role !== "student") continue;
      await trx
        .insertInto("deck_members")
        .values({
          deck_id: deck.id,
          user_id: bm.userId,
          board_role: "student",
          source: "auto_student",
          included: true,
          created_at: now,
          updated_at: now,
        })
        .onConflict((oc) => oc.columns(["deck_id", "user_id"]).doNothing())
        .execute();
    }
  }
}

export async function updateBoardDeckSettings(input: {
  boardId: string;
  widgetElementId: string;
  title?: string;
  boardTitle?: string;
  language?: string;
  recipientMode?: RecipientMode;
  selectedUserIds?: readonly string[];
  members: readonly BoardMemberInput[];
}) {
  const now = Date.now();
  const memberMap = new Map(input.members.map((m) => [m.userId, m]));

  const deck = await withTransaction(async (trx) => {
    const existing = await trx
      .selectFrom("decks")
      .selectAll()
      .where("board_id", "=", input.boardId)
      .where("widget_element_id", "=", input.widgetElementId)
      .where("kind", "=", "board")
      .where("deleted_at", "is", null)
      .executeTakeFirst();
    if (!existing) throw new ApiError("not_found");

    const nextMode = input.recipientMode ?? existing.recipient_mode;
    const nextTitle = input.title !== undefined ? input.title.trim().slice(0, 120) || existing.title : existing.title;
    const nextBoardTitle = input.boardTitle !== undefined ? input.boardTitle.trim().slice(0, 120) : existing.board_title;
    const nextLang = input.language !== undefined ? input.language.trim().slice(0, 20) || existing.language : existing.language;

    const updated = await trx
      .updateTable("decks")
      .set({ title: nextTitle, board_title: nextBoardTitle, language: nextLang, recipient_mode: nextMode, updated_at: now })
      .where("id", "=", existing.id)
      .returningAll()
      .executeTakeFirstOrThrow();

    if (input.selectedUserIds !== undefined || input.recipientMode !== undefined) {
      const currentRows = await trx.selectFrom("deck_members").selectAll().where("deck_id", "=", existing.id).execute();
      const currentByUser = new Map(currentRows.map((r) => [r.user_id, r]));

      const desired = new Map<string, { role: BoardRole; source: "auto_student" | "manual" }>();
      if (nextMode === "all_students") {
        for (const bm of input.members) {
          if (bm.role === "student") {
            desired.set(bm.userId, { role: "student", source: "auto_student" });
          }
        }
        if (input.selectedUserIds !== undefined) {
          for (const uid of input.selectedUserIds) {
            const bm = memberMap.get(uid);
            if (bm && bm.role === "teacher") {
              desired.set(uid, { role: "teacher", source: "manual" });
            }
          }
        } else {
          // Keep existing manual teacher inclusions when only switching mode back to all_students
          for (const row of currentRows) {
            const bm = memberMap.get(row.user_id);
            if (bm && bm.role === "teacher" && row.source === "manual" && row.included) {
              desired.set(row.user_id, { role: "teacher", source: "manual" });
            }
          }
        }
      } else {
        const picked = input.selectedUserIds ?? currentRows.filter((r) => r.included).map((r) => r.user_id);
        for (const uid of picked) {
          const bm = memberMap.get(uid);
          if (bm) desired.set(uid, { role: bm.role, source: "manual" });
        }
      }

      // Snapshot & remove users no longer in desired set
      for (const row of currentRows) {
        if (!desired.has(row.user_id)) {
          if (row.included) {
            await snapshotDeckToPersonalForUser(trx, existing.id, nextTitle, row.user_id, now);
          }
          await trx
            .deleteFrom("deck_members")
            .where("deck_id", "=", existing.id)
            .where("user_id", "=", row.user_id)
            .execute();
        }
      }

      // Upsert desired recipients
      for (const [uid, info] of desired.entries()) {
        const prev = currentByUser.get(uid);
        if (!prev) {
          await trx
            .insertInto("deck_members")
            .values({
              deck_id: existing.id,
              user_id: uid,
              board_role: info.role,
              source: info.source,
              included: true,
              created_at: now,
              updated_at: now,
            })
            .execute();
        } else {
          await trx
            .updateTable("deck_members")
            .set({ board_role: info.role, source: info.source, included: true, updated_at: now })
            .where("deck_id", "=", existing.id)
            .where("user_id", "=", uid)
            .execute();
        }
      }
    }

    return updated;
  });

  return buildBoardDeckView(deck, input.members);
}

export async function addBoardDeckCard(input: {
  boardId: string;
  widgetElementId: string;
  actorId: string;
  front: string;
  back: string;
  example?: string;
}): Promise<CardPublic> {
  const deck = await db
    .selectFrom("decks")
    .selectAll()
    .where("board_id", "=", input.boardId)
    .where("widget_element_id", "=", input.widgetElementId)
    .where("kind", "=", "board")
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!deck) throw new ApiError("not_found");
  return insertCardRecord(deck.id, input.actorId, {
    front: input.front,
    back: input.back,
    example: input.example,
  });
}

export async function updateBoardDeckCard(input: {
  boardId: string;
  widgetElementId: string;
  cardId: string;
  front?: string;
  back?: string;
  example?: string;
}): Promise<CardPublic> {
  const deck = await db
    .selectFrom("decks")
    .select("id")
    .where("board_id", "=", input.boardId)
    .where("widget_element_id", "=", input.widgetElementId)
    .where("kind", "=", "board")
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!deck) throw new ApiError("not_found");

  const card = await db
    .selectFrom("cards")
    .selectAll()
    .where("id", "=", input.cardId)
    .where("deck_id", "=", deck.id)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!card) throw new ApiError("not_found");

  return updateCardRecord(card, { front: input.front, back: input.back, example: input.example });
}

export async function deleteBoardDeckCard(input: {
  boardId: string;
  widgetElementId: string;
  cardId: string;
}): Promise<void> {
  const deck = await db
    .selectFrom("decks")
    .select("id")
    .where("board_id", "=", input.boardId)
    .where("widget_element_id", "=", input.widgetElementId)
    .where("kind", "=", "board")
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!deck) throw new ApiError("not_found");

  const now = Date.now();
  await withTransaction(async (trx) => {
    const res = await trx
      .updateTable("cards")
      .set({ deleted_at: now, updated_at: now })
      .where("id", "=", input.cardId)
      .where("deck_id", "=", deck.id)
      .where("deleted_at", "is", null)
      .executeTakeFirst();
    if (Number(res.numUpdatedRows) === 0) throw new ApiError("not_found");
    await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", deck.id).execute();
  });
}

export async function syncBoardMembersWebhook(boardId: string, members: readonly BoardMemberInput[]): Promise<void> {
  const now = Date.now();
  await withTransaction(async (trx) => {
    const decks = await trx
      .selectFrom("decks")
      .selectAll()
      .where("board_id", "=", boardId)
      .where("kind", "=", "board")
      .where("deleted_at", "is", null)
      .execute();

    for (const deck of decks) {
      await reconcileDeckRecipientsInTrx(trx, deck, members, now);
    }
  });
}

export async function archiveBoardDecksWebhook(boardId: string, widgetElementId?: string): Promise<void> {
  const now = Date.now();
  await withTransaction(async (trx) => {
    let q = trx
      .selectFrom("decks")
      .selectAll()
      .where("board_id", "=", boardId)
      .where("kind", "=", "board")
      .where("deleted_at", "is", null);

    if (widgetElementId !== undefined) {
      q = q.where("widget_element_id", "=", widgetElementId);
    }
    const decks = await q.execute();

    for (const deck of decks) {
      const members = await trx
        .selectFrom("deck_members")
        .select(["user_id"])
        .where("deck_id", "=", deck.id)
        .where("included", "=", true)
        .execute();

      for (const m of members) {
        await snapshotDeckToPersonalForUser(trx, deck.id, deck.title, m.user_id, now);
      }
      await trx.deleteFrom("deck_members").where("deck_id", "=", deck.id).execute();
      await trx.updateTable("decks").set({ deleted_at: now, updated_at: now }).where("id", "=", deck.id).execute();
    }
  });
}

export async function deleteUserAccountData(userId: string): Promise<void> {
  await withTransaction(async (trx) => {
    await trx.deleteFrom("review_logs").where("user_id", "=", userId).execute();
    await trx.deleteFrom("card_progress").where("user_id", "=", userId).execute();
    await trx.deleteFrom("deck_members").where("user_id", "=", userId).execute();
    await trx
      .deleteFrom("decks")
      .where("kind", "=", "personal")
      .where("owner_id", "=", userId)
      .execute();
    // Avoid dangling foreign references on board decks created by the deleted user
    await sql`UPDATE decks SET owner_id = 'deleted' WHERE kind = 'board' AND owner_id = ${userId}`.execute(trx);
  });
}

export async function setCardLearnedState(
  userId: string,
  cardId: string,
  learned: boolean,
): Promise<CardProgressPublic> {
  const card = await db
    .selectFrom("cards")
    .select(["id", "deck_id"])
    .where("id", "=", cardId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!card) throw new ApiError("not_found");
  const { canRead } = await resolveDeckAccess(userId, card.deck_id);
  if (!canRead) throw new ApiError("forbidden");

  const now = Date.now();
  const existing = await db
    .selectFrom("card_progress")
    .selectAll()
    .where("user_id", "=", userId)
    .where("card_id", "=", cardId)
    .executeTakeFirst();

  const row = await db
    .insertInto("card_progress")
    .values({
      user_id: userId,
      card_id: cardId,
      state: existing?.state ?? "new",
      due_at: learned ? existing?.due_at ?? now : now,
      interval_days: existing?.interval_days ?? 0,
      ease_factor: existing?.ease_factor ?? 2.5,
      reps: existing?.reps ?? 0,
      lapses: existing?.lapses ?? 0,
      easy_streak: learned ? existing?.easy_streak ?? 0 : 0,
      learned,
      last_reviewed_at: existing?.last_reviewed_at ?? null,
      updated_at: now,
    })
    .onConflict((oc) =>
      oc.columns(["user_id", "card_id"]).doUpdateSet({
        learned,
        easy_streak: learned ? existing?.easy_streak ?? 0 : 0,
        due_at: learned ? existing?.due_at ?? now : now,
        updated_at: now,
      }),
    )
    .returningAll()
    .executeTakeFirstOrThrow();

  return toProgressPublic(row);
}

export async function updateBoardDeckMeta(input: {
  boardId: string;
  widgetElementId: string;
  title?: string;
  boardTitle?: string;
}): Promise<void> {
  const now = Date.now();
  const existing = await db
    .selectFrom("decks")
    .selectAll()
    .where("board_id", "=", input.boardId)
    .where("widget_element_id", "=", input.widgetElementId)
    .where("kind", "=", "board")
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!existing) return;

  const title = input.title !== undefined ? input.title.trim().slice(0, 120) || existing.title : existing.title;
  const boardTitle = input.boardTitle !== undefined ? input.boardTitle.trim().slice(0, 120) : existing.board_title;
  if (title === existing.title && boardTitle === existing.board_title) return;

  await db
    .updateTable("decks")
    .set({ title, board_title: boardTitle, updated_at: now })
    .where("id", "=", existing.id)
    .execute();
}

export async function updateBoardTitleWebhook(boardId: string, boardTitle: string): Promise<void> {
  const clean = boardTitle.trim().slice(0, 120);
  if (clean === "") return;
  const now = Date.now();
  await db
    .updateTable("decks")
    .set({ board_title: clean, updated_at: now })
    .where("board_id", "=", boardId)
    .where("deleted_at", "is", null)
    .execute();
}

// ---------------------------------------------------------------------------
// Board Notebook API (per-user floating notebook on a Brdysch board)
// ---------------------------------------------------------------------------

async function loadNotebookDeckDetail(
  deck: DeckRow,
  members: readonly BoardMemberInput[],
): Promise<{
  deck: DeckPublic;
  cards: CardPublic[];
  recipients: DeckRecipient[];
}> {
  if (deck.kind === "board") {
    return buildBoardDeckView(deck, members);
  }
  const cardRows = await db
    .selectFrom("cards")
    .selectAll()
    .where("deck_id", "=", deck.id)
    .where("deleted_at", "is", null)
    .orderBy("position", "asc")
    .orderBy("created_at", "asc")
    .execute();
  const cards = cardRows.map((c) => toCardPublic(c, null));
  return {
    deck: toDeckPublic(deck, { canEdit: true, cardCount: cards.length, dueCount: cards.length }),
    cards,
    recipients: [],
  };
}

async function resolveNotebookDeckAccess(
  boardId: string,
  deckId: string,
  userId: string,
  role: BoardRole,
): Promise<DeckRow> {
  const deck = await db
    .selectFrom("decks")
    .selectAll()
    .where("id", "=", deckId)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!deck) throw new ApiError("not_found");

  if (role === "teacher") {
    if (deck.kind === "board" && deck.board_id === boardId) return deck;
    if (deck.kind === "personal" && deck.owner_id === userId) return deck;
    throw new ApiError("forbidden");
  }

  // Student notebook strictly edits only that student's own personal decks.
  if (deck.kind === "personal" && deck.owner_id === userId) return deck;
  throw new ApiError("forbidden");
}

export async function listBoardNotebook(input: {
  boardId: string;
  userId: string;
  role: BoardRole;
  boardTitle?: string;
  members: readonly BoardMemberInput[];
}): Promise<{
  decks: DeckPublic[];
  activeDeck: { deck: DeckPublic; cards: CardPublic[]; recipients: DeckRecipient[] } | null;
}> {
  const now = Date.now();
  if (input.role === "teacher") {
    const rows = await db
      .selectFrom("decks")
      .selectAll()
      .where("board_id", "=", input.boardId)
      .where("kind", "=", "board")
      .where("deleted_at", "is", null)
      .orderBy("created_at", "asc")
      .execute();

    if (rows.length === 0) {
      return { decks: [], activeDeck: null };
    }

    const first = rows[0]!;
    const activeDeck = await buildBoardDeckView(first, input.members);
    const decks = rows.map((r) =>
      toDeckPublic(r, {
        canEdit: true,
        cardCount: r.id === first.id ? activeDeck.cards.length : 0,
        dueCount: r.id === first.id ? activeDeck.cards.length : 0,
      }),
    );
    return { decks, activeDeck };
  }

  // Student: personal decks owned by userId (decks created on this board listed first).
  const rows = await db
    .selectFrom("decks")
    .selectAll()
    .where("kind", "=", "personal")
    .where("owner_id", "=", input.userId)
    .where("deleted_at", "is", null)
    .orderBy("created_at", "asc")
    .execute();

  if (rows.length === 0) {
    return { decks: [], activeDeck: null };
  }

  rows.sort((a, b) => {
    const aMatch = a.board_id === input.boardId ? 0 : 1;
    const bMatch = b.board_id === input.boardId ? 0 : 1;
    if (aMatch !== bMatch) return aMatch - bMatch;
    return a.created_at - b.created_at;
  });

  const stats = await deckStatsForUser(
    input.userId,
    rows.map((r) => r.id),
    now,
  );
  const first = rows[0]!;
  const activeDeck = await loadNotebookDeckDetail(first, input.members);
  const decks = rows.map((r) => {
    const s = stats.get(r.id) ?? { cardCount: 0, dueCount: 0 };
    return toDeckPublic(r, { canEdit: true, ...s });
  });
  return { decks, activeDeck };
}

export async function createNotebookDeck(input: {
  boardId: string;
  userId: string;
  role: BoardRole;
  title: string;
  boardTitle?: string;
  language?: string;
  members: readonly BoardMemberInput[];
}): Promise<{ deck: DeckPublic; cards: CardPublic[]; recipients: DeckRecipient[] }> {
  const title = input.title.trim().slice(0, 120);
  if (title === "") throw new ApiError("validation_error", "Deck title is required");
  const language = (input.language ?? "en-US").trim().slice(0, 20) || "en-US";
  const now = Date.now();
  const deckId = newId();

  if (input.role === "teacher") {
    const deck = await withTransaction(async (trx) => {
      const row: DeckRow = {
        id: deckId,
        kind: "board",
        owner_id: input.userId,
        title,
        description: "",
        language,
        srs_settings: null,
        source_deck_id: null,
        board_id: input.boardId,
        board_title: (input.boardTitle ?? "").trim().slice(0, 120),
        widget_element_id: deckId,
        recipient_mode: "all_students",
        created_at: now,
        updated_at: now,
        deleted_at: null,
      };
      await trx.insertInto("decks").values(row).execute();
      await reconcileDeckRecipientsInTrx(trx, row, input.members, now);
      return row;
    });
    return buildBoardDeckView(deck, input.members);
  }

  const row: DeckRow = {
    id: deckId,
    kind: "personal",
    owner_id: input.userId,
    title,
    description: "",
    language,
    srs_settings: null,
    source_deck_id: null,
    board_id: input.boardId,
    board_title: (input.boardTitle ?? "").trim().slice(0, 120),
    widget_element_id: null,
    recipient_mode: "custom",
    created_at: now,
    updated_at: now,
    deleted_at: null,
  };
  await db.insertInto("decks").values(row).execute();
  return {
    deck: toDeckPublic(row, { canEdit: true, cardCount: 0, dueCount: 0 }),
    cards: [],
    recipients: [],
  };
}

export async function getNotebookDeck(input: {
  boardId: string;
  deckId: string;
  userId: string;
  role: BoardRole;
  members: readonly BoardMemberInput[];
}) {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  return loadNotebookDeckDetail(deck, input.members);
}

export async function addNotebookCard(input: {
  boardId: string;
  deckId: string;
  userId: string;
  role: BoardRole;
  front: string;
  back: string;
  example?: string;
}): Promise<CardPublic> {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  return insertCardRecord(deck.id, input.userId, {
    front: input.front,
    back: input.back,
    example: input.example,
  });
}

export async function updateNotebookCard(input: {
  boardId: string;
  deckId: string;
  cardId: string;
  userId: string;
  role: BoardRole;
  front?: string;
  back?: string;
  example?: string;
}): Promise<CardPublic> {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  const card = await db
    .selectFrom("cards")
    .selectAll()
    .where("id", "=", input.cardId)
    .where("deck_id", "=", deck.id)
    .where("deleted_at", "is", null)
    .executeTakeFirst();
  if (!card) throw new ApiError("not_found");
  return updateCardRecord(card, { front: input.front, back: input.back, example: input.example });
}

export async function deleteNotebookCard(input: {
  boardId: string;
  deckId: string;
  cardId: string;
  userId: string;
  role: BoardRole;
}): Promise<void> {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  const now = Date.now();
  await withTransaction(async (trx) => {
    const res = await trx
      .updateTable("cards")
      .set({ deleted_at: now, updated_at: now })
      .where("id", "=", input.cardId)
      .where("deck_id", "=", deck.id)
      .where("deleted_at", "is", null)
      .executeTakeFirst();
    if (Number(res.numUpdatedRows) === 0) throw new ApiError("not_found");
    await trx.updateTable("decks").set({ updated_at: now }).where("id", "=", deck.id).execute();
  });
}

export async function updateNotebookDeckSettings(input: {
  boardId: string;
  deckId: string;
  userId: string;
  role: BoardRole;
  title?: string;
  boardTitle?: string;
  language?: string;
  recipientMode?: RecipientMode;
  selectedUserIds?: readonly string[];
  members: readonly BoardMemberInput[];
}) {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  if (deck.kind === "board" && deck.widget_element_id) {
    return updateBoardDeckSettings({
      boardId: input.boardId,
      widgetElementId: deck.widget_element_id,
      title: input.title,
      boardTitle: input.boardTitle,
      language: input.language,
      recipientMode: input.recipientMode,
      selectedUserIds: input.selectedUserIds,
      members: input.members,
    });
  }

  const updated = await updateDeckMeta(input.userId, deck.id, {
    title: input.title,
    language: input.language,
  });
  const detail = await getUserDeckWithCards(input.userId, deck.id);
  return { deck: updated, cards: detail.cards, recipients: [] as DeckRecipient[] };
}

export async function deleteNotebookDeck(input: {
  boardId: string;
  deckId: string;
  userId: string;
  role: BoardRole;
}): Promise<void> {
  const deck = await resolveNotebookDeckAccess(input.boardId, input.deckId, input.userId, input.role);
  if (deck.kind === "board") {
    await archiveBoardDecksWebhook(input.boardId, deck.widget_element_id ?? undefined);
    return;
  }
  await deletePersonalDeck(input.userId, deck.id);
}


// ---------------------------------------------------------------------------
// Personal Deck Sharing & Invite Links
// ---------------------------------------------------------------------------

function generateInviteToken(): string {
  return randomBytes(12).toString("base64url");
}

export async function getDeckAccessInfo(
  userId: string,
  deckId: string,
): Promise<{
  deck: DeckPublic;
  myRole: DeckAccessRole;
  members: DeckMemberPublic[];
  invites: { viewer: DeckInvitePublic | null; editor: DeckInvitePublic | null } | null;
}> {
  const { deck, canRead, isOwner, accessRole } = await resolveDeckAccess(userId, deckId);
  if (!canRead) throw new ApiError("forbidden");

  const memberRows = await db
    .selectFrom("deck_members")
    .selectAll()
    .where("deck_id", "=", deckId)
    .where("included", "=", true)
    .orderBy("created_at", "asc")
    .execute();

  const ids = new Set<string>();
  if (deck.kind === "personal") ids.add(deck.owner_id);
  for (const m of memberRows) ids.add(m.user_id);

  const idUsers = await fetchIdUsersBatch(Array.from(ids)).catch(() => new Map());

  const members: DeckMemberPublic[] = [];
  if (deck.kind === "personal") {
    const ownerUser = idUsers.get(deck.owner_id);
    members.push({
      userId: deck.owner_id,
      name: ownerUser?.name ?? "Owner",
      email: ownerUser?.email ?? "",
      avatarUrl: ownerUser?.avatarUrl ?? null,
      role: "owner",
      source: "owner",
      isSelf: deck.owner_id === userId,
      joinedAt: deck.created_at,
    });
    for (const m of memberRows) {
      if (m.user_id === deck.owner_id) continue;
      const u = idUsers.get(m.user_id);
      members.push({
        userId: m.user_id,
        name: u?.name ?? "Member",
        email: u?.email ?? "",
        avatarUrl: u?.avatarUrl ?? null,
        role: m.share_role === "editor" ? "editor" : "viewer",
        source: "invite",
        isSelf: m.user_id === userId,
        joinedAt: m.created_at,
      });
    }
  } else {
    for (const m of memberRows) {
      const u = idUsers.get(m.user_id);
      members.push({
        userId: m.user_id,
        name: u?.name ?? "Member",
        email: u?.email ?? "",
        avatarUrl: u?.avatarUrl ?? null,
        role: m.board_role === "teacher" ? "editor" : "viewer",
        source: "board",
        isSelf: m.user_id === userId,
        joinedAt: m.created_at,
      });
    }
  }

  let invites: { viewer: DeckInvitePublic | null; editor: DeckInvitePublic | null } | null = null;
  if (isOwner && deck.kind === "personal") {
    const inviteRows = await db
      .selectFrom("deck_invites")
      .selectAll()
      .where("deck_id", "=", deckId)
      .where("revoked_at", "is", null)
      .orderBy("created_at", "desc")
      .execute();

    const viewerRow = inviteRows.find((r) => r.role === "viewer");
    const editorRow = inviteRows.find((r) => r.role === "editor");
    invites = {
      viewer: viewerRow ? { role: "viewer", token: viewerRow.token, createdAt: viewerRow.created_at } : null,
      editor: editorRow ? { role: "editor", token: editorRow.token, createdAt: editorRow.created_at } : null,
    };
  }

  const now = Date.now();
  const stats = (await deckStatsForUser(userId, [deckId], now)).get(deckId) ?? { cardCount: 0, dueCount: 0 };
  const preview = members.slice(0, 6).map((m) => ({ userId: m.userId, name: m.name, role: m.role }));

  return {
    deck: toDeckPublic(deck, {
      canEdit: accessRole === "owner" || accessRole === "editor",
      isOwner,
      accessRole,
      memberCount: members.length,
      membersPreview: members.length > 1 || !isOwner ? preview : [],
      ...stats,
    }),
    myRole: accessRole,
    members,
    invites,
  };
}

export async function createOrGetDeckInvite(
  userId: string,
  deckId: string,
  role: DeckShareRole,
  reset = false,
): Promise<DeckInvitePublic> {
  const { deck, isOwner } = await resolveDeckAccess(userId, deckId);
  if (deck.kind !== "personal" || !isOwner) {
    throw new ApiError("forbidden", "Only the deck owner can manage invite links");
  }

  const now = Date.now();
  return withTransaction(async (trx) => {
    if (!reset) {
      const existing = await trx
        .selectFrom("deck_invites")
        .selectAll()
        .where("deck_id", "=", deckId)
        .where("role", "=", role)
        .where("revoked_at", "is", null)
        .orderBy("created_at", "desc")
        .executeTakeFirst();
      if (existing) {
        return { role: existing.role, token: existing.token, createdAt: existing.created_at };
      }
    }

    await trx
      .updateTable("deck_invites")
      .set({ revoked_at: now })
      .where("deck_id", "=", deckId)
      .where("role", "=", role)
      .where("revoked_at", "is", null)
      .execute();

    const token = generateInviteToken();
    await trx
      .insertInto("deck_invites")
      .values({
        id: newId(),
        deck_id: deckId,
        token,
        role,
        created_by: userId,
        created_at: now,
        revoked_at: null,
      })
      .execute();

    return { role, token, createdAt: now };
  });
}

export async function revokeDeckInvite(
  userId: string,
  deckId: string,
  role: DeckShareRole,
): Promise<void> {
  const { deck, isOwner } = await resolveDeckAccess(userId, deckId);
  if (deck.kind !== "personal" || !isOwner) {
    throw new ApiError("forbidden", "Only the deck owner can revoke invite links");
  }
  await db
    .updateTable("deck_invites")
    .set({ revoked_at: Date.now() })
    .where("deck_id", "=", deckId)
    .where("role", "=", role)
    .where("revoked_at", "is", null)
    .execute();
}

export async function acceptDeckInvite(
  userId: string,
  rawToken: string,
): Promise<{ deck: DeckPublic; role: DeckAccessRole }> {
  const token = rawToken.trim();
  if (!token) throw new ApiError("not_found", "Invite link is invalid or has expired");

  const invite = await db
    .selectFrom("deck_invites as di")
    .innerJoin("decks as d", "d.id", "di.deck_id")
    .select([
      "di.id as invite_id",
      "di.deck_id",
      "di.role",
      "d.kind",
      "d.owner_id",
    ])
    .where("di.token", "=", token)
    .where("di.revoked_at", "is", null)
    .where("d.deleted_at", "is", null)
    .executeTakeFirst();

  if (!invite || invite.kind !== "personal") {
    throw new ApiError("not_found", "Invite link is invalid or has expired");
  }

  if (invite.owner_id === userId) {
    const detail = await getUserDeckWithCards(userId, invite.deck_id);
    return { deck: detail.deck, role: "owner" };
  }

  const now = Date.now();
  const effectiveRole = await withTransaction(async (trx) => {
    const existing = await trx
      .selectFrom("deck_members")
      .selectAll()
      .where("deck_id", "=", invite.deck_id)
      .where("user_id", "=", userId)
      .executeTakeFirst();

    const nextRole: DeckShareRole =
      existing && existing.included && existing.share_role === "editor"
        ? "editor"
        : invite.role;

    if (!existing) {
      await trx
        .insertInto("deck_members")
        .values({
          deck_id: invite.deck_id,
          user_id: userId,
          board_role: nextRole === "editor" ? "teacher" : "student",
          share_role: nextRole,
          source: "invite",
          included: true,
          created_at: now,
          updated_at: now,
        })
        .execute();
    } else {
      await trx
        .updateTable("deck_members")
        .set({
          board_role: nextRole === "editor" ? "teacher" : "student",
          share_role: nextRole,
          source: "invite",
          included: true,
          updated_at: now,
        })
        .where("deck_id", "=", invite.deck_id)
        .where("user_id", "=", userId)
        .execute();
    }
    return nextRole;
  });

  const detail = await getUserDeckWithCards(userId, invite.deck_id);
  return { deck: detail.deck, role: effectiveRole };
}

export async function updateSharedMemberRole(
  actorId: string,
  deckId: string,
  targetUserId: string,
  role: DeckShareRole,
) {
  const { deck, isOwner } = await resolveDeckAccess(actorId, deckId);
  if (deck.kind !== "personal" || !isOwner) {
    throw new ApiError("forbidden", "Only the deck owner can change member roles");
  }
  if (targetUserId === deck.owner_id) {
    throw new ApiError("validation_error", "Owner role cannot be changed");
  }

  const now = Date.now();
  const res = await db
    .updateTable("deck_members")
    .set({
      share_role: role,
      board_role: role === "editor" ? "teacher" : "student",
      updated_at: now,
    })
    .where("deck_id", "=", deckId)
    .where("user_id", "=", targetUserId)
    .where("included", "=", true)
    .executeTakeFirst();

  if (Number(res.numUpdatedRows ?? 0) === 0) {
    throw new ApiError("not_found", "Member not found");
  }

  return getDeckAccessInfo(actorId, deckId);
}

export async function removeSharedMember(
  actorId: string,
  deckId: string,
  targetUserId: string,
): Promise<void> {
  const { deck, isOwner } = await resolveDeckAccess(actorId, deckId);
  if (actorId !== targetUserId && (deck.kind !== "personal" || !isOwner)) {
    throw new ApiError("forbidden", "Only the deck owner can remove members");
  }
  if (targetUserId === deck.owner_id) {
    throw new ApiError("validation_error", "Deck owner cannot be removed");
  }

  const now = Date.now();
  const res = await db
    .updateTable("deck_members")
    .set({ included: false, updated_at: now })
    .where("deck_id", "=", deckId)
    .where("user_id", "=", targetUserId)
    .where("included", "=", true)
    .executeTakeFirst();

  if (Number(res.numUpdatedRows ?? 0) === 0) {
    throw new ApiError("not_found", "Member not found");
  }
}
