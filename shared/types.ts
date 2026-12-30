export type Id = string;
export type Theme = "light" | "dark";
export type DeckKind = "personal" | "board";
export type RecipientMode = "all_students" | "custom";
export type BoardRole = "teacher" | "student";
export type DeckMemberSource = "auto_student" | "manual" | "invite";
export type DeckShareRole = "editor" | "viewer";
export type DeckAccessRole = "owner" | DeckShareRole;
export type CardState = "new" | "learning" | "review" | "relearning";
export type ReviewRating = 1 | 2 | 3 | 4;

export interface SrsSettings {
  againMinutes: number;
  hardFirstHours: number;
  goodFirstDays: number;
  goodSecondDays: number;
  easyFirstDays: number;
  /** 0 = disabled; >0 marks a card as learned after N consecutive Easy ratings. */
  easyStreakLimit: number;
  /** When true, cards rated Again are re-queued into the current session. */
  endlessMode: boolean;
  /** When true, cards are shuffled at the start of each practice session. */
  shuffle: boolean;
}

export type ApiErrorCode =
  | "unauthenticated"
  | "forbidden"
  | "not_found"
  | "validation_error"
  | "conflict"
  | "unsupported_media_type"
  | "internal_error";

export interface UserPublic {
  id: Id;
  email: string;
  name: string;
  avatarUrl: string | null;
  theme: Theme;
  createdAt: number;
}

export interface DeckMemberPreview {
  userId: Id;
  name: string;
  role: DeckAccessRole;
}

export interface DeckPublic {
  id: Id;
  kind: DeckKind;
  ownerId: Id;
  title: string;
  description: string;
  language: string;
  srsSettings: SrsSettings;
  sourceDeckId: Id | null;
  boardId: Id | null;
  boardTitle: string | null;
  widgetElementId: Id | null;
  recipientMode: RecipientMode;
  canEdit: boolean;
  isOwner: boolean;
  accessRole: DeckAccessRole;
  memberCount: number;
  membersPreview: DeckMemberPreview[];
  cardCount: number;
  dueCount: number;
  createdAt: number;
  updatedAt: number;
}

export interface DeckMemberPublic {
  userId: Id;
  name: string;
  email: string;
  avatarUrl: string | null;
  role: DeckAccessRole;
  source: "owner" | "invite" | "board";
  isSelf: boolean;
  joinedAt: number;
}

export interface DeckInvitePublic {
  role: DeckShareRole;
  token: string;
  createdAt: number;
}

export interface CardProgressPublic {
  state: CardState;
  dueAt: number;
  intervalDays: number;
  easeFactor: number;
  reps: number;
  lapses: number;
  easyStreak: number;
  learned: boolean;
  lastReviewedAt: number | null;
  updatedAt: number;
}

export interface CardPublic {
  id: Id;
  deckId: Id;
  front: string;
  back: string;
  example: string;
  createdBy: Id;
  position: number;
  createdAt: number;
  updatedAt: number;
  progress: CardProgressPublic | null;
}

export interface DeckRecipient {
  userId: Id;
  name: string;
  email: string;
  avatarUrl: string | null;
  boardRole: BoardRole;
  source: DeckMemberSource;
  included: boolean;
}

export interface BoardMemberInput {
  userId: Id;
  role: BoardRole;
}

export interface ReviewLogInput {
  id: Id;
  cardId: Id;
  rating: ReviewRating;
  reviewedAt: number;
}
