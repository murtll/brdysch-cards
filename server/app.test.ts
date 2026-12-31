import { afterAll, beforeAll, describe, expect, it, vi } from "vitest";
import type { FastifyInstance } from "fastify";
import { createTestSchema, type TestSchema } from "./db/testHelpers";

const USERS = new Map([
  ["teacher-1", { id: "teacher-1", email: "t1@example.com", name: "Teacher One", avatarUrl: null, theme: "light", createdAt: 1 }],
  ["student-1", { id: "student-1", email: "s1@example.com", name: "Student One", avatarUrl: null, theme: "light", createdAt: 2 }],
  ["student-2", { id: "student-2", email: "s2@example.com", name: "Student Two", avatarUrl: null, theme: "light", createdAt: 3 }],
  ["student-3", { id: "student-3", email: "s3@example.com", name: "Student Three", avatarUrl: null, theme: "light", createdAt: 4 }],
]);

vi.mock("./auth/idClient", () => ({
  resolveIdSession: async (input: { bearerToken?: string | null; cookieHeader?: string }) => {
    const token = input.bearerToken ?? input.cookieHeader?.replace("sid=", "") ?? "";
    const user = USERS.get(token);
    return user ? { user } : null;
  },
  logoutIdSession: async () => null,
  fetchIdUsersBatch: async (ids: readonly string[]) => {
    const m = new Map();
    for (const id of ids) {
      const u = USERS.get(id);
      if (u) m.set(id, u);
    }
    return m;
  },
  updateIdTheme: async (userId: string, theme: "light" | "dark") => {
    const u = USERS.get(userId)!;
    return { ...u, theme };
  },
}));

vi.mock("./lib/boardsClient", () => ({
  fetchUserBoardsFromBrdysch: async () => null,
}));

let testSchema: TestSchema;
let app: FastifyInstance;
let closeDb: () => Promise<void>;

beforeAll(async () => {
  testSchema = await createTestSchema("cards_app");
  const [{ buildApp }, dbMod] = await Promise.all([import("./app"), import("./db/index")]);
  closeDb = dbMod.closeDb;
  app = await buildApp();
});

afterAll(async () => {
  await app?.close();
  await closeDb?.();
  await testSchema?.cleanup();
});

function authHeader(userId: string) {
  return { authorization: `Bearer ${userId}` };
}

describe("brdysch-cards API", () => {
  it("handles board widget decks, default student recipients, new student auto-link, read-only & copy, and personal snapshot on removal", async () => {
    // 1. Teacher creates a vocab widget on board-1 with student-1 & teacher-1
    const ensured = await app.inject({
      method: "POST",
      url: "/internal/board-decks/ensure",
      payload: {
        boardId: "board-1",
        widgetElementId: "el-1",
        title: "Lesson 1 Vocab",
        boardTitle: "English Club",
        createdBy: "teacher-1",
        members: [
          { userId: "teacher-1", role: "teacher" },
          { userId: "student-1", role: "student" },
        ],
      },
    });
    expect(ensured.statusCode).toBe(200);
    const boardDeckId = ensured.json().deck.id as string;
    const recipients1 = ensured.json().recipients as Array<{ userId: string; included: boolean }>;
    expect(recipients1.find((r) => r.userId === "student-1")?.included).toBe(true);
    expect(recipients1.find((r) => r.userId === "teacher-1")?.included).toBe(false);

    // 2. Teacher adds a word via board widget
    const addedCard = await app.inject({
      method: "POST",
      url: "/internal/board-decks/board-1/el-1/cards",
      payload: {
        actorId: "teacher-1",
        front: "serendipity",
        back: "счастливая случайность",
        example: "Meeting her was pure serendipity.",
      },
    });
    expect(addedCard.statusCode).toBe(201);
    const cardId = addedCard.json().card.id as string;

    // Teacher does NOT see deck by default in mobile app; student-1 DOES
    const teacherDecksBefore = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("teacher-1") });
    expect(teacherDecksBefore.json().decks).toHaveLength(0);

    const s1Decks = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("student-1") });
    expect(s1Decks.json().decks).toHaveLength(1);
    expect(s1Decks.json().decks[0].canEdit).toBe(false);
    expect(s1Decks.json().decks[0].cardCount).toBe(1);
    expect(s1Decks.json().decks[0].boardTitle).toBe("English Club");

    // 3. Student-1 cannot edit or add cards to the board deck directly
    const s1EditAttempt = await app.inject({
      method: "POST",
      url: `/api/decks/${boardDeckId}/cards`,
      headers: authHeader("student-1"),
      payload: { front: "hack", back: "взлом" },
    });
    expect(s1EditAttempt.statusCode).toBe(403);

    // 4. Student-1 reviews the card
    const revRes = await app.inject({
      method: "POST",
      url: "/api/reviews",
      headers: authHeader("student-1"),
      payload: {
        reviews: [{ id: "rev-1", cardId, rating: 3, reviewedAt: Date.now() }],
      },
    });
    expect(revRes.statusCode).toBe(200);
    expect(revRes.json().applied).toBe(1);
    expect(revRes.json().progress[cardId].reps).toBe(1);

    // 5. New student (student-2) joins the board -> automatically sees existing words!
    const syncMembers = await app.inject({
      method: "POST",
      url: "/internal/boards/board-1/members/sync",
      payload: {
        members: [
          { userId: "teacher-1", role: "teacher" },
          { userId: "student-1", role: "student" },
          { userId: "student-2", role: "student" },
        ],
      },
    });
    expect(syncMembers.statusCode).toBe(204);

    const s2Deck = await app.inject({
      method: "GET",
      url: `/api/decks/${boardDeckId}`,
      headers: authHeader("student-2"),
    });
    expect(s2Deck.statusCode).toBe(200);
    expect(s2Deck.json().cards).toHaveLength(1);
    expect(s2Deck.json().cards[0].front).toBe("serendipity");

    // 5b. Renaming widget or board propagates title & boardTitle immediately
    const renameWidget = await app.inject({
      method: "PATCH",
      url: "/internal/board-decks/board-1/el-1/meta",
      payload: { title: "Unit 2 Words" },
    });
    expect(renameWidget.statusCode).toBe(204);
    const renameBoard = await app.inject({
      method: "POST",
      url: "/internal/boards/board-1/meta",
      payload: { boardTitle: "German Club" },
    });
    expect(renameBoard.statusCode).toBe(204);
    const s2Renamed = await app.inject({
      method: "GET",
      url: `/api/decks/${boardDeckId}`,
      headers: authHeader("student-2"),
    });
    expect(s2Renamed.json().deck.title).toBe("Unit 2 Words");
    expect(s2Renamed.json().deck.boardTitle).toBe("German Club");

    // 6. Teacher enables "include self" in widget settings -> teacher now sees deck & canEdit = true
    const settingsRes = await app.inject({
      method: "PATCH",
      url: "/internal/board-decks/board-1/el-1/settings",
      payload: {
        recipientMode: "all_students",
        selectedUserIds: ["teacher-1"],
        members: [
          { userId: "teacher-1", role: "teacher" },
          { userId: "student-1", role: "student" },
          { userId: "student-2", role: "student" },
        ],
      },
    });
    expect(settingsRes.statusCode).toBe(200);
    const teacherDecksAfter = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("teacher-1") });
    expect(teacherDecksAfter.json().decks).toHaveLength(1);
    expect(teacherDecksAfter.json().decks[0].canEdit).toBe(true);

    // 6b. Teacher can also unsubscribe/remove board deck for themselves without affecting student-1 or student-2
    const teacherLeave = await app.inject({
      method: "DELETE",
      url: `/api/decks/${boardDeckId}`,
      headers: authHeader("teacher-1"),
    });
    expect(teacherLeave.statusCode).toBe(204);
    const teacherAfterLeave = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("teacher-1") });
    expect(teacherAfterLeave.json().decks).toHaveLength(0);
    // Re-syncing board members does not re-add unsubscribed user, and student-2 still has the deck
    await app.inject({
      method: "POST",
      url: "/internal/boards/board-1/members/sync",
      payload: {
        members: [
          { userId: "teacher-1", role: "teacher" },
          { userId: "student-1", role: "student" },
          { userId: "student-2", role: "student" },
        ],
      },
    });
    const s2StillHas = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("student-2") });
    expect(s2StillHas.json().decks.some((d: { id: string }) => d.id === boardDeckId)).toBe(true);

    // 7. Student-2 explicitly copies the board deck to personal -> gets editable copy
    const s2Copy = await app.inject({
      method: "POST",
      url: `/api/decks/${boardDeckId}/copy`,
      headers: authHeader("student-2"),
      payload: { title: "My Copy" },
    });
    expect(s2Copy.statusCode).toBe(201);
    expect(s2Copy.json().deck.kind).toBe("personal");
    expect(s2Copy.json().deck.canEdit).toBe(true);
    expect(s2Copy.json().cards).toHaveLength(1);

    // 8. Student-1 is removed from the board -> board deck is converted to a personal copy preserving words & progress!
    const removeS1 = await app.inject({
      method: "POST",
      url: "/internal/boards/board-1/members/sync",
      payload: {
        members: [
          { userId: "teacher-1", role: "teacher" },
          { userId: "student-2", role: "student" },
        ],
      },
    });
    expect(removeS1.statusCode).toBe(204);

    // Teacher adds a second word after student-1 was removed
    await app.inject({
      method: "POST",
      url: "/internal/board-decks/board-1/el-1/cards",
      payload: { actorId: "teacher-1", front: "ephemeral", back: "мимолетный" },
    });

    const s1AfterRemoval = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("student-1") });
    expect(s1AfterRemoval.json().decks).toHaveLength(1);
    const savedPersonalId = s1AfterRemoval.json().decks[0].id as string;
    expect(savedPersonalId).not.toBe(boardDeckId);
    expect(s1AfterRemoval.json().decks[0].kind).toBe("personal");
    expect(s1AfterRemoval.json().decks[0].canEdit).toBe(true);

    const s1SavedDetail = await app.inject({
      method: "GET",
      url: `/api/decks/${savedPersonalId}`,
      headers: authHeader("student-1"),
    });
    expect(s1SavedDetail.json().cards).toHaveLength(1);
    expect(s1SavedDetail.json().cards[0].front).toBe("serendipity");
    expect(s1SavedDetail.json().cards[0].progress.reps).toBe(1);
  });

  it("supports offline-created personal decks & sync push/pull for student-3", async () => {
    const now = Date.now();
    const push = await app.inject({
      method: "POST",
      url: "/api/sync/push",
      headers: authHeader("student-3"),
      payload: {
        upsertDecks: [{ id: "local-deck-1", title: "Offline CSV Deck", updatedAt: now }],
        upsertCards: [
          { id: "local-card-1", deckId: "local-deck-1", front: "apple", back: "яблоко", updatedAt: now },
          { id: "local-card-2", deckId: "local-deck-1", front: "pear", back: "груша", updatedAt: now },
        ],
        reviews: [{ id: "local-rev-1", cardId: "local-card-1", rating: 4, reviewedAt: now }],
      },
    });
    expect(push.statusCode).toBe(200);

    const pull = await app.inject({
      method: "GET",
      url: "/api/sync/pull?since=0",
      headers: authHeader("student-3"),
    });
    expect(pull.statusCode).toBe(200);
    expect(pull.json().decks).toHaveLength(1);
    expect(pull.json().cards).toHaveLength(2);
    const apple = pull.json().cards.find((c: { id: string }) => c.id === "local-card-1");
    expect(apple.progress.reps).toBe(1);
    expect(apple.progress.intervalDays).toBe(4);
    expect(apple.progress.easyStreak).toBe(1);
    expect(apple.progress.learned).toBe(false);

    // 2 more Easy ratings -> hits default easyStreakLimit = 3 -> learned!
    await app.inject({
      method: "POST",
      url: "/api/reviews",
      headers: authHeader("student-3"),
      payload: {
        reviews: [
          { id: "local-rev-2", cardId: "local-card-1", rating: 4, reviewedAt: now + 1000 },
          { id: "local-rev-3", cardId: "local-card-1", rating: 4, reviewedAt: now + 2000 },
        ],
      },
    });
    const after3 = await app.inject({ method: "GET", url: "/api/decks/local-deck-1", headers: authHeader("student-3") });
    const card1 = after3.json().cards.find((c: { id: string }) => c.id === "local-card-1");
    expect(card1.progress.learned).toBe(true);
    expect(after3.json().deck.dueCount).toBe(1);

    // User can unmark learned and resume studying
    const unmark = await app.inject({
      method: "POST",
      url: "/api/cards/local-card-1/learned",
      headers: authHeader("student-3"),
      payload: { learned: false },
    });
    expect(unmark.statusCode).toBe(200);
    expect(unmark.json().progress.learned).toBe(false);
    expect(unmark.json().progress.easyStreak).toBe(0);
  });

  it("isolates student notebooks into personal decks while teacher notebook decks sync to all students", async () => {
    const members = [
      { userId: "teacher-1", role: "teacher" },
      { userId: "student-1", role: "student" },
      { userId: "student-2", role: "student" },
    ];
    // Opening notebook does not auto-create empty decks until user creates one
    const teacherNbEmpty = await app.inject({
      method: "GET",
      url: `/internal/boards/board-nb/notebook?userId=teacher-1&role=teacher&boardTitle=German%20A1&membersJson=${encodeURIComponent(JSON.stringify(members))}`,
    });
    expect(teacherNbEmpty.statusCode).toBe(200);
    expect(teacherNbEmpty.json().decks).toHaveLength(0);
    expect(teacherNbEmpty.json().activeDeck).toBeNull();

    const tCreated = await app.inject({
      method: "POST",
      url: "/internal/boards/board-nb/notebook/decks",
      payload: { userId: "teacher-1", role: "teacher", title: "Lesson 1", boardTitle: "German A1", members },
    });
    expect(tCreated.statusCode).toBe(201);
    const tDeckId = tCreated.json().deck.id as string;
    expect(tCreated.json().deck.kind).toBe("board");
    expect(tCreated.json().deck.boardTitle).toBe("German A1");

    // Teacher adds a word -> student-2 gets it read-only
    await app.inject({
      method: "POST",
      url: `/internal/boards/board-nb/notebook/decks/${tDeckId}/cards`,
      payload: { userId: "teacher-1", role: "teacher", front: "das Haus", back: "дом" },
    });
    const s2View = await app.inject({ method: "GET", url: `/api/decks/${tDeckId}`, headers: authHeader("student-2") });
    expect(s2View.statusCode).toBe(200);
    expect(s2View.json().cards).toHaveLength(1);
    expect(s2View.json().deck.canEdit).toBe(false);

    // Student-1 creates multiple personal decks in their own notebook on the board
    const s1Created1 = await app.inject({
      method: "POST",
      url: "/internal/boards/board-nb/notebook/decks",
      payload: { userId: "student-1", role: "student", title: "Verbs", boardTitle: "German A1", members },
    });
    expect(s1Created1.statusCode).toBe(201);
    const s1DeckId = s1Created1.json().deck.id as string;
    expect(s1Created1.json().deck.kind).toBe("personal");
    expect(s1Created1.json().deck.canEdit).toBe(true);
    expect(s1Created1.json().deck.boardTitle).toBe("German A1");

    await app.inject({
      method: "POST",
      url: "/internal/boards/board-nb/notebook/decks",
      payload: { userId: "student-1", role: "student", title: "Nouns", boardTitle: "German A1", members },
    });

    await app.inject({
      method: "POST",
      url: `/internal/boards/board-nb/notebook/decks/${s1DeckId}/cards`,
      payload: { userId: "student-1", role: "student", front: "die Katze", back: "кошка" },
    });

    // Student-2 does NOT see student-1 personal notebook decks
    const s2Decks = await app.inject({ method: "GET", url: "/api/decks", headers: authHeader("student-2") });
    expect(s2Decks.json().decks.some((d: { id: string }) => d.id === s1DeckId)).toBe(false);

    // Student-1 cannot mutate teacher board deck via notebook endpoint
    const forbidden = await app.inject({
      method: "POST",
      url: `/internal/boards/board-nb/notebook/decks/${tDeckId}/cards`,
      payload: { userId: "student-1", role: "student", front: "hack", back: "x" },
    });
    expect(forbidden.statusCode).toBe(403);
  });

  it("shares personal decks via invite links with viewer/editor roles, requires account, lists members, and supports role changes and removal", async () => {
    // 1. Owner (teacher-1) creates a personal deck with 1 card
    const created = await app.inject({
      method: "POST",
      url: "/api/decks",
      headers: authHeader("teacher-1"),
      payload: {
        title: "Shared German",
        language: "de-DE",
        cards: [{ front: "der Apfel", back: "яблоко", example: "Ich esse einen Apfel." }],
      },
    });
    expect(created.statusCode).toBe(201);
    const deckId = created.json().deck.id as string;
    const cardId = created.json().cards[0].id as string;

    // 2. Owner generates Viewer and Editor invite links
    const viewerInvRes = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/invites`,
      headers: authHeader("teacher-1"),
      payload: { role: "viewer" },
    });
    expect(viewerInvRes.statusCode).toBe(200);
    const viewerToken = viewerInvRes.json().invite.token as string;

    const editorInvRes = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/invites`,
      headers: authHeader("teacher-1"),
      payload: { role: "editor" },
    });
    expect(editorInvRes.statusCode).toBe(200);
    const editorToken = editorInvRes.json().invite.token as string;
    expect(editorToken).not.toBe(viewerToken);

    // 3. Unauthenticated user has NO access to invite or deck
    const unauthAccept = await app.inject({
      method: "POST",
      url: `/api/invites/${viewerToken}/accept`,
    });
    expect(unauthAccept.statusCode).toBe(401);

    const unauthAccess = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}/access`,
    });
    expect(unauthAccess.statusCode).toBe(401);

    // 4. Non-member signed-in user has no access before accepting
    const s1Before = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}`,
      headers: authHeader("student-1"),
    });
    expect(s1Before.statusCode).toBe(403);

    // 5. student-1 joins via Viewer link
    const s1Join = await app.inject({
      method: "POST",
      url: `/api/invites/${viewerToken}/accept`,
      headers: authHeader("student-1"),
    });
    expect(s1Join.statusCode).toBe(200);
    expect(s1Join.json().role).toBe("viewer");
    expect(s1Join.json().deck.canEdit).toBe(false);
    expect(s1Join.json().deck.isOwner).toBe(false);
    expect(s1Join.json().deck.accessRole).toBe("viewer");
    expect(s1Join.json().deck.memberCount).toBe(2);

    // Viewer cannot add cards, rename deck, or create invite links
    const s1AddFail = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/cards`,
      headers: authHeader("student-1"),
      payload: { front: "nope", back: "нет" },
    });
    expect(s1AddFail.statusCode).toBe(403);

    const s1InviteFail = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/invites`,
      headers: authHeader("student-1"),
      payload: { role: "viewer" },
    });
    expect(s1InviteFail.statusCode).toBe(403);

    // Viewer CAN review cards on the shared personal deck (isolated progress)
    const s1Rev = await app.inject({
      method: "POST",
      url: "/api/reviews",
      headers: authHeader("student-1"),
      payload: {
        reviews: [{ id: "rev-share-1", cardId, rating: 3, reviewedAt: Date.now() }],
      },
    });
    expect(s1Rev.statusCode).toBe(200);
    expect(s1Rev.json().applied).toBe(1);

    // 6. student-2 joins via Editor link -> can add cards & edit deck
    const s2Join = await app.inject({
      method: "POST",
      url: `/api/invites/${editorToken}/accept`,
      headers: authHeader("student-2"),
    });
    expect(s2Join.statusCode).toBe(200);
    expect(s2Join.json().role).toBe("editor");
    expect(s2Join.json().deck.canEdit).toBe(true);
    expect(s2Join.json().deck.memberCount).toBe(3);

    const s2Add = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/cards`,
      headers: authHeader("student-2"),
      payload: { front: "die Brücke", back: "мост" },
    });
    expect(s2Add.statusCode).toBe(201);

    // Owner sees the new card and all 3 members in access list
    const ownerAccess = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}/access`,
      headers: authHeader("teacher-1"),
    });
    expect(ownerAccess.statusCode).toBe(200);
    expect(ownerAccess.json().members).toHaveLength(3);
    expect(ownerAccess.json().members.map((m: { userId: string; role: string }) => [m.userId, m.role])).toEqual([
      ["teacher-1", "owner"],
      ["student-1", "viewer"],
      ["student-2", "editor"],
    ]);
    expect(ownerAccess.json().invites.viewer.token).toBe(viewerToken);
    expect(ownerAccess.json().invites.editor.token).toBe(editorToken);

    // Viewer also sees who has access, without seeing owner's invite links
    const s1Access = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}/access`,
      headers: authHeader("student-1"),
    });
    expect(s1Access.statusCode).toBe(200);
    expect(s1Access.json().members).toHaveLength(3);
    expect(s1Access.json().invites).toBeNull();

    // 7. Resetting viewer link invalidates old token
    const resetRes = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/invites`,
      headers: authHeader("teacher-1"),
      payload: { role: "viewer", reset: true },
    });
    expect(resetRes.statusCode).toBe(200);
    const newViewerToken = resetRes.json().invite.token as string;
    expect(newViewerToken).not.toBe(viewerToken);

    const oldTokenFail = await app.inject({
      method: "POST",
      url: `/api/invites/${viewerToken}/accept`,
      headers: authHeader("student-3"),
    });
    expect(oldTokenFail.statusCode).toBe(404);

    // 8. Owner promotes student-1 to editor, removes student-2
    const promote = await app.inject({
      method: "PATCH",
      url: `/api/decks/${deckId}/members/student-1`,
      headers: authHeader("teacher-1"),
      payload: { role: "editor" },
    });
    expect(promote.statusCode).toBe(200);
    expect(promote.json().members.find((m: { userId: string }) => m.userId === "student-1")?.role).toBe("editor");

    const s1AddNow = await app.inject({
      method: "POST",
      url: `/api/decks/${deckId}/cards`,
      headers: authHeader("student-1"),
      payload: { front: "gemütlich", back: "уютный" },
    });
    expect(s1AddNow.statusCode).toBe(201);

    const removeS2 = await app.inject({
      method: "DELETE",
      url: `/api/decks/${deckId}/members/student-2`,
      headers: authHeader("teacher-1"),
    });
    expect(removeS2.statusCode).toBe(204);

    const s2After = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}`,
      headers: authHeader("student-2"),
    });
    expect(s2After.statusCode).toBe(403);

    // 9. student-1 leaves the shared deck; owner still has the deck and all 3 cards
    const s1Leave = await app.inject({
      method: "DELETE",
      url: `/api/decks/${deckId}`,
      headers: authHeader("student-1"),
    });
    expect(s1Leave.statusCode).toBe(204);

    const ownerDeck = await app.inject({
      method: "GET",
      url: `/api/decks/${deckId}`,
      headers: authHeader("teacher-1"),
    });
    expect(ownerDeck.statusCode).toBe(200);
    expect(ownerDeck.json().cards).toHaveLength(3);
  });

  it("rejects duplicate card fronts case-insensitively with trim per deck", async () => {
    const deckARes = await app.inject({
      method: "POST",
      url: "/api/decks",
      headers: authHeader("teacher-1"),
      payload: {
        title: "Dup Test A",
        cards: [
          { front: "der Apfel", back: "яблоко" },
          { front: "  DER APFEL ", back: "яблоко 2" },
        ],
      },
    });
    expect(deckARes.statusCode).toBe(201);
    const deckAId = deckARes.json().deck.id as string;
    expect(deckARes.json().cards).toHaveLength(1);
    const cardAId = deckARes.json().cards[0].id as string;

    // Duplicate on POST /cards (different case + leading/trailing spaces + different back)
    const dupAdd = await app.inject({
      method: "POST",
      url: `/api/decks/${deckAId}/cards`,
      headers: authHeader("teacher-1"),
      payload: { front: "  Der apfel  ", back: "другой перевод" },
    });
    expect(dupAdd.statusCode).toBe(409);
    expect(dupAdd.json().error.message).toBe("This word is already in the Deck");

    // Different front with same back is allowed
    const secondCardRes = await app.inject({
      method: "POST",
      url: `/api/decks/${deckAId}/cards`,
      headers: authHeader("teacher-1"),
      payload: { front: "die Birne", back: "яблоко" },
    });
    expect(secondCardRes.statusCode).toBe(201);
    const cardBId = secondCardRes.json().card.id as string;

    // Editing own card with different case is allowed; renaming to another card front fails
    const editSame = await app.inject({
      method: "PATCH",
      url: `/api/cards/${cardAId}`,
      headers: authHeader("teacher-1"),
      payload: { front: "Der Apfel", back: "яблоко" },
    });
    expect(editSame.statusCode).toBe(200);

    const editToDup = await app.inject({
      method: "PATCH",
      url: `/api/cards/${cardBId}`,
      headers: authHeader("teacher-1"),
      payload: { front: "  DER APFEL " },
    });
    expect(editToDup.statusCode).toBe(409);
    expect(editToDup.json().error.message).toBe("This word is already in the Deck");

    // Same word in another deck is allowed
    const deckBRes = await app.inject({
      method: "POST",
      url: "/api/decks",
      headers: authHeader("teacher-1"),
      payload: { title: "Dup Test B" },
    });
    const deckBId = deckBRes.json().deck.id as string;
    const addToB = await app.inject({
      method: "POST",
      url: `/api/decks/${deckBId}/cards`,
      headers: authHeader("teacher-1"),
      payload: { front: "der Apfel", back: "яблоко" },
    });
    expect(addToB.statusCode).toBe(201);

    // Sync push skips duplicate fronts without failing batch
    const syncPush = await app.inject({
      method: "POST",
      url: "/api/sync/push",
      headers: authHeader("teacher-1"),
      payload: {
        upsertCards: [
          { id: "sync-dup-1", deckId: deckAId, front: "  die birne ", back: "груша", updatedAt: Date.now() },
          { id: "sync-ok-1", deckId: deckAId, front: "die Orange", back: "апельсин", updatedAt: Date.now() },
        ],
      },
    });
    expect(syncPush.statusCode).toBe(200);

    const deckAAfter = await app.inject({
      method: "GET",
      url: `/api/decks/${deckAId}`,
      headers: authHeader("teacher-1"),
    });
    expect(deckAAfter.json().cards).toHaveLength(3);

    // Deleting allows re-adding
    const delRes = await app.inject({
      method: "DELETE",
      url: `/api/cards/${cardBId}`,
      headers: authHeader("teacher-1"),
    });
    expect(delRes.statusCode).toBe(204);

    const reAdd = await app.inject({
      method: "POST",
      url: `/api/decks/${deckAId}/cards`,
      headers: authHeader("teacher-1"),
      payload: { front: "die Birne", back: "груша" },
    });
    expect(reAdd.statusCode).toBe(201);
  });

  it("serves apple-app-site-association for Universal Links", async () => {
    const res = await app.inject({ method: "GET", url: "/.well-known/apple-app-site-association" });
    expect(res.statusCode).toBe(200);
    expect(res.headers["content-type"]).toContain("application/json");
    const detail = res.json().applinks.details[0];
    expect(detail.appIDs).toContain("2UX429TD9H.online.brdysch.brdyschCards");
    expect(detail.paths).toContain("/join/*");
  });
});
