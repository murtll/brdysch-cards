import type { Generated } from "kysely";
import type {
  BoardRole,
  CardState,
  DeckKind,
  DeckMemberSource,
  DeckShareRole,
  RecipientMode,
  SrsSettings,
} from "../../shared/types";

export interface DecksTable {
  id: string;
  kind: DeckKind;
  owner_id: string;
  title: string;
  description: Generated<string>;
  language: Generated<string>;
  srs_settings: SrsSettings | null;
  source_deck_id: string | null;
  board_id: string | null;
  board_title: Generated<string>;
  widget_element_id: string | null;
  recipient_mode: Generated<RecipientMode>;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface CardsTable {
  id: string;
  deck_id: string;
  front: string;
  back: string;
  example: Generated<string>;
  created_by: string;
  position: Generated<number>;
  created_at: number;
  updated_at: number;
  deleted_at: number | null;
}

export interface DeckMembersTable {
  deck_id: string;
  user_id: string;
  board_role: BoardRole;
  share_role: Generated<DeckShareRole | null>;
  source: DeckMemberSource;
  included: Generated<boolean>;
  created_at: number;
  updated_at: number;
}

export interface DeckInvitesTable {
  id: string;
  deck_id: string;
  token: string;
  role: DeckShareRole;
  created_by: string;
  created_at: number;
  revoked_at: number | null;
}

export interface CardProgressTable {
  user_id: string;
  card_id: string;
  state: CardState;
  due_at: number;
  interval_days: number;
  ease_factor: number;
  reps: number;
  lapses: number;
  easy_streak: Generated<number>;
  learned: Generated<boolean>;
  last_reviewed_at: number | null;
  updated_at: number;
}

export interface ReviewLogsTable {
  id: string;
  user_id: string;
  card_id: string;
  rating: number;
  reviewed_at: number;
  interval_days: number;
  ease_factor: number;
}

export interface Database {
  decks: DecksTable;
  cards: CardsTable;
  deck_members: DeckMembersTable;
  deck_invites: DeckInvitesTable;
  card_progress: CardProgressTable;
  review_logs: ReviewLogsTable;
}
