import type { FastifyInstance } from "fastify";
import type { BoardMemberInput, RecipientMode } from "../../shared/types";
import { requireInternalAccess } from "../auth/session";
import {
  addBoardDeckCard,
  archiveBoardDecksWebhook,
  deleteBoardDeckCard,
  deleteUserAccountData,
  addNotebookCard,
  createNotebookDeck,
  deleteNotebookCard,
  deleteNotebookDeck,
  ensureBoardDeck,
  getNotebookDeck,
  listBoardNotebook,
  updateNotebookCard,
  updateNotebookDeckSettings,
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
  NotebookAddCardBody,
  NotebookCreateDeckBody,
  NotebookDeckCardParam,
  NotebookDeckParam,
  NotebookDeckQuery,
  NotebookQuery,
  NotebookSettingsBody,
  NotebookUpdateCardBody,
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

  app.get(
    "/internal/boards/:boardId/notebook",
    { schema: { params: BOARD_PARAM, querystring: NotebookQuery } },
    async (request) => {
      const { boardId } = request.params as { boardId: string };
      const q = request.query as {
        userId: string;
        role: "teacher" | "student";
        boardTitle?: string;
        membersJson?: string;
      };
      let members: BoardMemberInput[] = [];
      if (q.membersJson) {
        try {
          members = JSON.parse(q.membersJson) as BoardMemberInput[];
        } catch {}
      }
      return listBoardNotebook({
        boardId,
        userId: q.userId,
        role: q.role,
        boardTitle: q.boardTitle,
        members,
      });
    },
  );

  app.post(
    "/internal/boards/:boardId/notebook/decks",
    { schema: { params: BOARD_PARAM, body: NotebookCreateDeckBody } },
    async (request, reply) => {
      const { boardId } = request.params as { boardId: string };
      const body = request.body as {
        userId: string;
        role: "teacher" | "student";
        title: string;
        boardTitle?: string;
        language?: string;
        members: BoardMemberInput[];
      };
      const created = await createNotebookDeck({ boardId, ...body });
      return reply.code(201).send(created);
    },
  );

  app.get(
    "/internal/boards/:boardId/notebook/decks/:deckId",
    { schema: { params: NotebookDeckParam, querystring: NotebookQuery } },
    async (request) => {
      const { boardId, deckId } = request.params as { boardId: string; deckId: string };
      const q = request.query as { userId: string; role: "teacher" | "student"; membersJson?: string };
      let members: BoardMemberInput[] = [];
      if (q.membersJson) {
        try {
          members = JSON.parse(q.membersJson) as BoardMemberInput[];
        } catch {}
      }
      return getNotebookDeck({ boardId, deckId, userId: q.userId, role: q.role, members });
    },
  );

  app.post(
    "/internal/boards/:boardId/notebook/decks/:deckId/cards",
    { schema: { params: NotebookDeckParam, body: NotebookAddCardBody } },
    async (request, reply) => {
      const { boardId, deckId } = request.params as { boardId: string; deckId: string };
      const body = request.body as {
        userId: string;
        role: "teacher" | "student";
        front: string;
        back: string;
        example?: string;
      };
      const card = await addNotebookCard({ boardId, deckId, ...body });
      return reply.code(201).send({ card });
    },
  );

  app.patch(
    "/internal/boards/:boardId/notebook/decks/:deckId/cards/:cardId",
    { schema: { params: NotebookDeckCardParam, body: NotebookUpdateCardBody } },
    async (request) => {
      const { boardId, deckId, cardId } = request.params as { boardId: string; deckId: string; cardId: string };
      const body = request.body as {
        userId: string;
        role: "teacher" | "student";
        front?: string;
        back?: string;
        example?: string;
      };
      return { card: await updateNotebookCard({ boardId, deckId, cardId, ...body }) };
    },
  );

  app.delete(
    "/internal/boards/:boardId/notebook/decks/:deckId/cards/:cardId",
    { schema: { params: NotebookDeckCardParam, querystring: NotebookDeckQuery } },
    async (request, reply) => {
      const { boardId, deckId, cardId } = request.params as { boardId: string; deckId: string; cardId: string };
      const q = request.query as { userId: string; role: "teacher" | "student" };
      await deleteNotebookCard({ boardId, deckId, cardId, userId: q.userId, role: q.role });
      return reply.code(204).send();
    },
  );

  app.patch(
    "/internal/boards/:boardId/notebook/decks/:deckId/settings",
    { schema: { params: NotebookDeckParam, body: NotebookSettingsBody } },
    async (request) => {
      const { boardId, deckId } = request.params as { boardId: string; deckId: string };
      const body = request.body as Parameters<typeof updateNotebookDeckSettings>[0];
      return updateNotebookDeckSettings({ ...body, boardId, deckId });
    },
  );

  app.delete(
    "/internal/boards/:boardId/notebook/decks/:deckId",
    { schema: { params: NotebookDeckParam, querystring: NotebookDeckQuery } },
    async (request, reply) => {
      const { boardId, deckId } = request.params as { boardId: string; deckId: string };
      const q = request.query as { userId: string; role: "teacher" | "student" };
      await deleteNotebookDeck({ boardId, deckId, userId: q.userId, role: q.role });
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
