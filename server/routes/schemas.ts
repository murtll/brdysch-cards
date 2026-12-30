import { Type } from "@fastify/type-provider-typebox";

export const ID_PARAM = Type.Object({ deckId: Type.String({ minLength: 1, maxLength: 128 }) });
export const CARD_PARAM = Type.Object({ cardId: Type.String({ minLength: 1, maxLength: 128 }) });
export const BOARD_WIDGET_PARAM = Type.Object({
  boardId: Type.String({ minLength: 1, maxLength: 128 }),
  widgetElementId: Type.String({ minLength: 1, maxLength: 128 }),
});
export const BOARD_WIDGET_CARD_PARAM = Type.Object({
  boardId: Type.String({ minLength: 1, maxLength: 128 }),
  widgetElementId: Type.String({ minLength: 1, maxLength: 128 }),
  cardId: Type.String({ minLength: 1, maxLength: 128 }),
});
export const BOARD_PARAM = Type.Object({ boardId: Type.String({ minLength: 1, maxLength: 128 }) });
export const USER_PARAM = Type.Object({ userId: Type.String({ minLength: 1, maxLength: 128 }) });

export const ThemeBody = Type.Object({
  theme: Type.Union([Type.Literal("light"), Type.Literal("dark")]),
});

export const SrsSettingsSchema = Type.Object({
  againMinutes: Type.Optional(Type.Integer({ minimum: 1, maximum: 1440 })),
  hardFirstHours: Type.Optional(Type.Integer({ minimum: 1, maximum: 168 })),
  goodFirstDays: Type.Optional(Type.Integer({ minimum: 1, maximum: 30 })),
  goodSecondDays: Type.Optional(Type.Integer({ minimum: 1, maximum: 90 })),
  easyFirstDays: Type.Optional(Type.Integer({ minimum: 1, maximum: 90 })),
  easyStreakLimit: Type.Optional(Type.Integer({ minimum: 0, maximum: 20 })),
  endlessMode: Type.Optional(Type.Boolean()),
  shuffle: Type.Optional(Type.Boolean()),
});

export const SetLearnedBody = Type.Object({ learned: Type.Boolean() });

export const CreateDeckBody = Type.Object({
  id: Type.Optional(Type.String({ minLength: 1, maxLength: 128 })),
  title: Type.String({ minLength: 1, maxLength: 120 }),
  description: Type.Optional(Type.String({ maxLength: 500 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  srsSettings: Type.Optional(SrsSettingsSchema),
  cards: Type.Optional(
    Type.Array(
      Type.Object({
        id: Type.Optional(Type.String({ minLength: 1, maxLength: 128 })),
        front: Type.String({ minLength: 1, maxLength: 500 }),
        back: Type.String({ minLength: 1, maxLength: 500 }),
        example: Type.Optional(Type.String({ maxLength: 1000 })),
      }),
      { maxItems: 5000 },
    ),
  ),
});

export const UpdateDeckBody = Type.Object({
  title: Type.Optional(Type.String({ minLength: 1, maxLength: 120 })),
  description: Type.Optional(Type.String({ maxLength: 500 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  srsSettings: Type.Optional(SrsSettingsSchema),
});

export const CopyDeckBody = Type.Object({
  id: Type.Optional(Type.String({ minLength: 1, maxLength: 128 })),
  title: Type.Optional(Type.String({ minLength: 1, maxLength: 120 })),
});

export const CreateCardBody = Type.Object({
  id: Type.Optional(Type.String({ minLength: 1, maxLength: 128 })),
  front: Type.String({ minLength: 1, maxLength: 500 }),
  back: Type.String({ minLength: 1, maxLength: 500 }),
  example: Type.Optional(Type.String({ maxLength: 1000 })),
});

export const UpdateCardBody = Type.Object({
  front: Type.Optional(Type.String({ minLength: 1, maxLength: 500 })),
  back: Type.Optional(Type.String({ minLength: 1, maxLength: 500 })),
  example: Type.Optional(Type.String({ maxLength: 1000 })),
});

export const ReviewItemSchema = Type.Object({
  id: Type.String({ minLength: 1, maxLength: 128 }),
  cardId: Type.String({ minLength: 1, maxLength: 128 }),
  rating: Type.Union([Type.Literal(1), Type.Literal(2), Type.Literal(3), Type.Literal(4)]),
  reviewedAt: Type.Number(),
});

export const SubmitReviewsBody = Type.Object({
  reviews: Type.Array(ReviewItemSchema, { maxItems: 1000 }),
});

export const SyncPullQuery = Type.Object({
  since: Type.Optional(Type.String()),
});

export const SyncPushBody = Type.Object({
  upsertDecks: Type.Optional(
    Type.Array(
      Type.Object({
        id: Type.String({ minLength: 1, maxLength: 128 }),
        title: Type.String({ minLength: 1, maxLength: 120 }),
        description: Type.Optional(Type.String({ maxLength: 500 })),
        language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
        srsSettings: Type.Optional(SrsSettingsSchema),
        updatedAt: Type.Number(),
      }),
      { maxItems: 500 },
    ),
  ),
  deleteDeckIds: Type.Optional(Type.Array(Type.String({ minLength: 1, maxLength: 128 }), { maxItems: 500 })),
  upsertCards: Type.Optional(
    Type.Array(
      Type.Object({
        id: Type.String({ minLength: 1, maxLength: 128 }),
        deckId: Type.String({ minLength: 1, maxLength: 128 }),
        front: Type.String({ minLength: 1, maxLength: 500 }),
        back: Type.String({ minLength: 1, maxLength: 500 }),
        example: Type.Optional(Type.String({ maxLength: 1000 })),
        position: Type.Optional(Type.Integer()),
        updatedAt: Type.Number(),
      }),
      { maxItems: 5000 },
    ),
  ),
  deleteCardIds: Type.Optional(Type.Array(Type.String({ minLength: 1, maxLength: 128 }), { maxItems: 5000 })),
  reviews: Type.Optional(Type.Array(ReviewItemSchema, { maxItems: 2000 })),
  setLearned: Type.Optional(
    Type.Array(
      Type.Object({
        cardId: Type.String({ minLength: 1, maxLength: 128 }),
        learned: Type.Boolean(),
        updatedAt: Type.Number(),
      }),
      { maxItems: 2000 },
    ),
  ),
});

const BoardMemberSchema = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
});

export const EnsureBoardDeckBody = Type.Object({
  boardId: Type.String({ minLength: 1, maxLength: 128 }),
  widgetElementId: Type.String({ minLength: 1, maxLength: 128 }),
  title: Type.String({ minLength: 1, maxLength: 120 }),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  createdBy: Type.String({ minLength: 1, maxLength: 128 }),
  members: Type.Array(BoardMemberSchema, { maxItems: 500 }),
});

export const UpdateBoardDeckSettingsBody = Type.Object({
  title: Type.Optional(Type.String({ minLength: 1, maxLength: 120 })),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  recipientMode: Type.Optional(Type.Union([Type.Literal("all_students"), Type.Literal("custom")])),
  selectedUserIds: Type.Optional(Type.Array(Type.String({ minLength: 1, maxLength: 128 }), { maxItems: 500 })),
  members: Type.Array(BoardMemberSchema, { maxItems: 500 }),
});

export const AddBoardCardBody = Type.Object({
  actorId: Type.String({ minLength: 1, maxLength: 128 }),
  front: Type.String({ minLength: 1, maxLength: 500 }),
  back: Type.String({ minLength: 1, maxLength: 500 }),
  example: Type.Optional(Type.String({ maxLength: 1000 })),
});

export const SyncBoardMembersBody = Type.Object({
  members: Type.Array(BoardMemberSchema, { maxItems: 500 }),
});

export const UpdateBoardDeckMetaBody = Type.Object({
  title: Type.Optional(Type.String({ minLength: 1, maxLength: 120 })),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
});

export const UpdateBoardMetaBody = Type.Object({
  boardTitle: Type.String({ minLength: 1, maxLength: 120 }),
});

export const NotebookQuery = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
  membersJson: Type.Optional(Type.String()),
});

export const NotebookCreateDeckBody = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
  title: Type.String({ minLength: 1, maxLength: 120 }),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  members: Type.Array(BoardMemberSchema, { maxItems: 500 }),
});

export const NotebookDeckParam = Type.Object({
  boardId: Type.String({ minLength: 1, maxLength: 128 }),
  deckId: Type.String({ minLength: 1, maxLength: 128 }),
});

export const NotebookDeckCardParam = Type.Object({
  boardId: Type.String({ minLength: 1, maxLength: 128 }),
  deckId: Type.String({ minLength: 1, maxLength: 128 }),
  cardId: Type.String({ minLength: 1, maxLength: 128 }),
});

export const NotebookDeckQuery = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
});

export const NotebookAddCardBody = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
  front: Type.String({ minLength: 1, maxLength: 500 }),
  back: Type.String({ minLength: 1, maxLength: 500 }),
  example: Type.Optional(Type.String({ maxLength: 1000 })),
});

export const NotebookUpdateCardBody = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
  front: Type.Optional(Type.String({ minLength: 1, maxLength: 500 })),
  back: Type.Optional(Type.String({ minLength: 1, maxLength: 500 })),
  example: Type.Optional(Type.String({ maxLength: 1000 })),
});

export const NotebookSettingsBody = Type.Object({
  userId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("teacher"), Type.Literal("student")]),
  title: Type.Optional(Type.String({ minLength: 1, maxLength: 120 })),
  boardTitle: Type.Optional(Type.String({ maxLength: 120 })),
  language: Type.Optional(Type.String({ minLength: 2, maxLength: 20 })),
  recipientMode: Type.Optional(Type.Union([Type.Literal("all_students"), Type.Literal("custom")])),
  selectedUserIds: Type.Optional(Type.Array(Type.String({ minLength: 1, maxLength: 128 }), { maxItems: 500 })),
  members: Type.Array(BoardMemberSchema, { maxItems: 500 }),
});

export const DECK_MEMBER_PARAM = Type.Object({
  deckId: Type.String({ minLength: 1, maxLength: 128 }),
  userId: Type.String({ minLength: 1, maxLength: 128 }),
});

export const DECK_INVITE_ROLE_PARAM = Type.Object({
  deckId: Type.String({ minLength: 1, maxLength: 128 }),
  role: Type.Union([Type.Literal("editor"), Type.Literal("viewer")]),
});

export const INVITE_TOKEN_PARAM = Type.Object({
  token: Type.String({ minLength: 4, maxLength: 128 }),
});

export const CreateDeckInviteBody = Type.Object({
  role: Type.Union([Type.Literal("editor"), Type.Literal("viewer")]),
  reset: Type.Optional(Type.Boolean()),
});

export const UpdateMemberRoleBody = Type.Object({
  role: Type.Union([Type.Literal("editor"), Type.Literal("viewer")]),
});
