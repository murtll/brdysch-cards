import type { FastifyInstance } from "fastify";
import type { DeckShareRole, ReviewLogInput } from "../../shared/types";
import { requireUser } from "../auth/session";
import {
  acceptDeckInvite,
  addCardToUserDeck,
  copyDeckToPersonal,
  createOrGetDeckInvite,
  createPersonalDeck,
  deletePersonalDeck,
  deleteUserCard,
  getDeckAccessInfo,
  getUserDeckWithCards,
  listUserDecks,
  pullSyncState,
  pushSyncMutations,
  removeSharedMember,
  revokeDeckInvite,
  setCardLearnedState,
  submitReviews,
  updateDeckMeta,
  updateSharedMemberRole,
  updateUserCard,
} from "../services/decks";
import {
  CARD_PARAM,
  CopyDeckBody,
  CreateCardBody,
  CreateDeckBody,
  CreateDeckInviteBody,
  DECK_INVITE_ROLE_PARAM,
  DECK_MEMBER_PARAM,
  ID_PARAM,
  INVITE_TOKEN_PARAM,
  SetLearnedBody,
  SubmitReviewsBody,
  SyncPullQuery,
  SyncPushBody,
  UpdateCardBody,
  UpdateDeckBody,
  UpdateMemberRoleBody,
} from "./schemas";

export async function deckRoutes(app: FastifyInstance): Promise<void> {
  app.get("/decks", async (request, reply) => {
    const user = await requireUser(request, reply);
    return { decks: await listUserDecks(user.id) };
  });

  app.post("/decks", { schema: { body: CreateDeckBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const body = request.body as {
      id?: string;
      title: string;
      description?: string;
      language?: string;
      srsSettings?: Parameters<typeof createPersonalDeck>[1]["srsSettings"];
      cards?: Array<{ id?: string; front: string; back: string; example?: string }>;
    };
    const created = await createPersonalDeck(user.id, body);
    return reply.code(201).send(created);
  });

  app.get("/decks/:deckId", { schema: { params: ID_PARAM } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    return getUserDeckWithCards(user.id, deckId);
  });

  app.patch("/decks/:deckId", { schema: { params: ID_PARAM, body: UpdateDeckBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    const body = request.body as Parameters<typeof updateDeckMeta>[2];
    return { deck: await updateDeckMeta(user.id, deckId, body) };
  });

  app.delete("/decks/:deckId", { schema: { params: ID_PARAM } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    await deletePersonalDeck(user.id, deckId);
    return reply.code(204).send();
  });

  app.post("/decks/:deckId/copy", { schema: { params: ID_PARAM, body: CopyDeckBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    const body = (request.body ?? {}) as { id?: string; title?: string };
    const created = await copyDeckToPersonal(user.id, deckId, body);
    return reply.code(201).send(created);
  });

  app.get("/decks/:deckId/access", { schema: { params: ID_PARAM } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    return getDeckAccessInfo(user.id, deckId);
  });

  app.post(
    "/decks/:deckId/invites",
    { schema: { params: ID_PARAM, body: CreateDeckInviteBody } },
    async (request, reply) => {
      const user = await requireUser(request, reply);
      const { deckId } = request.params as { deckId: string };
      const { role, reset } = request.body as { role: DeckShareRole; reset?: boolean };
      const invite = await createOrGetDeckInvite(user.id, deckId, role, Boolean(reset));
      return { invite };
    },
  );

  app.delete(
    "/decks/:deckId/invites/:role",
    { schema: { params: DECK_INVITE_ROLE_PARAM } },
    async (request, reply) => {
      const user = await requireUser(request, reply);
      const { deckId, role } = request.params as { deckId: string; role: DeckShareRole };
      await revokeDeckInvite(user.id, deckId, role);
      return reply.code(204).send();
    },
  );

  app.patch(
    "/decks/:deckId/members/:userId",
    { schema: { params: DECK_MEMBER_PARAM, body: UpdateMemberRoleBody } },
    async (request, reply) => {
      const user = await requireUser(request, reply);
      const { deckId, userId } = request.params as { deckId: string; userId: string };
      const { role } = request.body as { role: DeckShareRole };
      return updateSharedMemberRole(user.id, deckId, userId, role);
    },
  );

  app.delete(
    "/decks/:deckId/members/:userId",
    { schema: { params: DECK_MEMBER_PARAM } },
    async (request, reply) => {
      const user = await requireUser(request, reply);
      const { deckId, userId } = request.params as { deckId: string; userId: string };
      await removeSharedMember(user.id, deckId, userId);
      return reply.code(204).send();
    },
  );

  app.post(
    "/invites/:token/accept",
    { schema: { params: INVITE_TOKEN_PARAM } },
    async (request, reply) => {
      const user = await requireUser(request, reply);
      const { token } = request.params as { token: string };
      return acceptDeckInvite(user.id, token);
    },
  );

  app.post("/decks/:deckId/cards", { schema: { params: ID_PARAM, body: CreateCardBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { deckId } = request.params as { deckId: string };
    const body = request.body as { id?: string; front: string; back: string; example?: string };
    const card = await addCardToUserDeck(user.id, deckId, body);
    return reply.code(201).send({ card });
  });

  app.patch("/cards/:cardId", { schema: { params: CARD_PARAM, body: UpdateCardBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { cardId } = request.params as { cardId: string };
    const body = request.body as { front?: string; back?: string; example?: string };
    return { card: await updateUserCard(user.id, cardId, body) };
  });

  app.delete("/cards/:cardId", { schema: { params: CARD_PARAM } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { cardId } = request.params as { cardId: string };
    await deleteUserCard(user.id, cardId);
    return reply.code(204).send();
  });

  app.post("/cards/:cardId/learned", { schema: { params: CARD_PARAM, body: SetLearnedBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { cardId } = request.params as { cardId: string };
    const { learned } = request.body as { learned: boolean };
    return { progress: await setCardLearnedState(user.id, cardId, learned) };
  });

  app.post("/reviews", { schema: { body: SubmitReviewsBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { reviews } = request.body as { reviews: ReviewLogInput[] };
    return submitReviews(user.id, reviews);
  });

  app.get("/sync/pull", { schema: { querystring: SyncPullQuery } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const { since } = request.query as { since?: string };
    const parsed = since ? Number(since) : 0;
    const sinceMs = Number.isFinite(parsed) && parsed > 0 ? parsed : 0;
    return pullSyncState(user.id, sinceMs);
  });

  app.post("/sync/push", { schema: { body: SyncPushBody } }, async (request, reply) => {
    const user = await requireUser(request, reply);
    const body = request.body as Parameters<typeof pushSyncMutations>[1];
    return pushSyncMutations(user.id, body);
  });
}
