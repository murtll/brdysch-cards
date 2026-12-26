CREATE TABLE IF NOT EXISTS decks (
  id TEXT PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN ('personal', 'board')),
  owner_id TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  source_deck_id TEXT,
  board_id TEXT,
  widget_element_id TEXT,
  recipient_mode TEXT NOT NULL DEFAULT 'all_students' CHECK (recipient_mode IN ('all_students', 'custom')),
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  deleted_at BIGINT
);

CREATE INDEX IF NOT EXISTS idx_decks_owner ON decks (owner_id) WHERE deleted_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_decks_board ON decks (board_id) WHERE kind = 'board' AND deleted_at IS NULL;
CREATE UNIQUE INDEX IF NOT EXISTS idx_decks_board_widget_active
  ON decks (board_id, widget_element_id)
  WHERE kind = 'board' AND deleted_at IS NULL;

CREATE TABLE IF NOT EXISTS cards (
  id TEXT PRIMARY KEY,
  deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
  front TEXT NOT NULL,
  back TEXT NOT NULL,
  example TEXT NOT NULL DEFAULT '',
  created_by TEXT NOT NULL,
  position INTEGER NOT NULL DEFAULT 0,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  deleted_at BIGINT
);

CREATE INDEX IF NOT EXISTS idx_cards_deck ON cards (deck_id, position, created_at);

CREATE TABLE IF NOT EXISTS deck_members (
  deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL,
  board_role TEXT NOT NULL DEFAULT 'student' CHECK (board_role IN ('teacher', 'student')),
  source TEXT NOT NULL DEFAULT 'auto_student' CHECK (source IN ('auto_student', 'manual')),
  included BOOLEAN NOT NULL DEFAULT TRUE,
  created_at BIGINT NOT NULL,
  updated_at BIGINT NOT NULL,
  PRIMARY KEY (deck_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_deck_members_user ON deck_members (user_id, included);

CREATE TABLE IF NOT EXISTS card_progress (
  user_id TEXT NOT NULL,
  card_id TEXT NOT NULL REFERENCES cards(id) ON DELETE CASCADE,
  state TEXT NOT NULL DEFAULT 'new' CHECK (state IN ('new', 'learning', 'review', 'relearning')),
  due_at BIGINT NOT NULL,
  interval_days DOUBLE PRECISION NOT NULL DEFAULT 0,
  ease_factor DOUBLE PRECISION NOT NULL DEFAULT 2.5,
  reps INTEGER NOT NULL DEFAULT 0,
  lapses INTEGER NOT NULL DEFAULT 0,
  last_reviewed_at BIGINT,
  updated_at BIGINT NOT NULL,
  PRIMARY KEY (user_id, card_id)
);

CREATE INDEX IF NOT EXISTS idx_card_progress_due ON card_progress (user_id, due_at);

CREATE TABLE IF NOT EXISTS review_logs (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  card_id TEXT NOT NULL REFERENCES cards(id) ON DELETE CASCADE,
  rating INTEGER NOT NULL CHECK (rating IN (1, 2, 3, 4)),
  reviewed_at BIGINT NOT NULL,
  interval_days DOUBLE PRECISION NOT NULL,
  ease_factor DOUBLE PRECISION NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_review_logs_user ON review_logs (user_id, reviewed_at);
