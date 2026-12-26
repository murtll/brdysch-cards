import type { FastifyInstance } from "fastify";
import type { BoardMemberInput, RecipientMode } from "../../shared/types";
import { requireInternalAccess } from "../auth/session";
import {
  addBoardDeckCard,
  archiveBoardDecksWebhook,
  deleteBoardDeckCard,
  deleteUserAccountData,
  ensureBoardDeck,
  syncBoardMembersWebhook,
  updateBoardDeckCard,
  updateBoardDeckMeta,
  updateBoardDeckSettings,
  updateBoardTitleWebhook,
} from "../services/decks";
import {
  AddBoardCardBody,
  BOARD_PARAM,
  BOARD_WIDGET_CARD_PARAM,
  BOARD_WIDGET_PARAM,
  EnsureBoardDeckBody,
  SyncBoardMembersBody,
  UpdateBoardDeckMetaBody,
  UpdateBoardMetaBody,
  USER_PARAM,
  UpdateBoardDeckSettingsBody,
  UpdateCardBody,
} from "./schemas";

export async function internalRoutes(app: FastifyInstance): Promise<void> {
  app.addHook("onRequest", async (request) => {
    if (request.url.startsWith("/internal/")) {
      requireInternalAccess(request);
    }
  });

  app.post("/internal/board-decks/ensure", { schema: { body: EnsureBoardDeckBody } }, async (request) => {
    const body = request.body as {
      boardId: string;
      widgetElementId: string;
      title: string;
      boardTitle?: string;
      language?: string;
      createdBy: string;
      members: BoardMemberInput[];
    };
    return ensureBoardDeck(body);
  });

  app.patch(
    "/internal/board-decks/:boardId/:widgetElementId/settings",
    { schema: { params: BOARD_WIDGET_PARAM, body: UpdateBoardDeckSettingsBody } },
    async (request) => {
      const { boardId, widgetElementId } = request.params as { boardId: string; widgetElementId: string };
      const body = request.body as {
        title?: string;
        boardTitle?: string;
        language?: string;
        recipientMode?: RecipientMode;
        selectedUserIds?: string[];
        members: BoardMemberInput[];
      };
      return updateBoardDeckSettings({ boardId, widgetElementId, ...body });
    },
  );

  app.post(
    "/internal/board-decks/:boardId/:widgetElementId/cards",
    { schema: { params: BOARD_WIDGET_PARAM, body: AddBoardCardBody } },
    async (request, reply) => {
      const { boardId, widgetElementId } = request.params as { boardId: string; widgetElementId: string };
      const body = request.body as { actorId: string; front: string; back: string; example?: string };
      const card = await addBoardDeckCard({ boardId, widgetElementId, ...body });
      return reply.code(201).send({ card });
    },
  );

  app.patch(
    "/internal/board-decks/:boardId/:widgetElementId/cards/:cardId",
    { schema: { params: BOARD_WIDGET_CARD_PARAM, body: UpdateCardBody } },
    async (request) => {
      const { boardId, widgetElementId, cardId } = request.params as {
        boardId: string;
        widgetElementId: string;
        cardId: string;
      };
      const body = request.body as { front?: string; back?: string; example?: string };
      return { card: await updateBoardDeckCard({ boardId, widgetElementId, cardId, ...body }) };
    },
  );

  app.delete(
    "/internal/board-decks/:boardId/:widgetElementId/cards/:cardId",
    { schema: { params: BOARD_WIDGET_CARD_PARAM } },
    async (request, reply) => {
      const { boardId, widgetElementId, cardId } = request.params as {
        boardId: string;
        widgetElementId: string;
        cardId: string;
      };
      await deleteBoardDeckCard({ boardId, widgetElementId, cardId });
      return reply.code(204).send();
    },
  );

  app.patch(
    "/internal/board-decks/:boardId/:widgetElementId/meta",
    { schema: { params: BOARD_WIDGET_PARAM, body: UpdateBoardDeckMetaBody } },
    async (request, reply) => {
      const { boardId, widgetElementId } = request.params as { boardId: string; widgetElementId: string };
      const body = request.body as { title?: string; boardTitle?: string };
      await updateBoardDeckMeta({ boardId, widgetElementId, ...body });
      return reply.code(204).send();
    },
  );

  app.post(
    "/internal/boards/:boardId/meta",
    { schema: { params: BOARD_PARAM, body: UpdateBoardMetaBody } },
    async (request, reply) => {
      const { boardId } = request.params as { boardId: string };
      const { boardTitle } = request.body as { boardTitle: string };
      await updateBoardTitleWebhook(boardId, boardTitle);
      return reply.code(204).send();
    },
  );

  app.post(
    "/internal/boards/:boardId/members/sync",
    { schema: { params: BOARD_PARAM, body: SyncBoardMembersBody } },
    async (request, reply) => {
      const { boardId } = request.params as { boardId: string };
      const { members } = request.body as { members: BoardMemberInput[] };
      await syncBoardMembersWebhook(boardId, members);
      return reply.code(204).send();
    },
  );

  app.post("/internal/boards/:boardId/deleted", { schema: { params: BOARD_PARAM } }, async (request, reply) => {
    const { boardId } = request.params as { boardId: string };
    await archiveBoardDecksWebhook(boardId);
    return reply.code(204).send();
  });

  app.post(
    "/internal/boards/:boardId/widgets/:widgetElementId/deleted",
    { schema: { params: BOARD_WIDGET_PARAM } },
    async (request, reply) => {
      const { boardId, widgetElementId } = request.params as { boardId: string; widgetElementId: string };
      await archiveBoardDecksWebhook(boardId, widgetElementId);
      return reply.code(204).send();
    },
  );

  app.delete("/internal/users/:userId", { schema: { params: USER_PARAM } }, async (request, reply) => {
    const { userId } = request.params as { userId: string };
    await deleteUserAccountData(userId);
    return reply.code(204).send();
  });
}
