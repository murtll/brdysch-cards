ALTER TABLE deck_members DROP CONSTRAINT IF EXISTS deck_members_source_check;
ALTER TABLE deck_members
  ADD CONSTRAINT deck_members_source_check CHECK (source IN ('auto_student', 'manual', 'invite'));

ALTER TABLE deck_members
  ADD COLUMN IF NOT EXISTS share_role TEXT CHECK (share_role IN ('editor', 'viewer'));

CREATE TABLE IF NOT EXISTS deck_invites (
  id TEXT PRIMARY KEY,
  deck_id TEXT NOT NULL REFERENCES decks(id) ON DELETE CASCADE,
  token TEXT NOT NULL UNIQUE,
  role TEXT NOT NULL CHECK (role IN ('editor', 'viewer')),
  created_by TEXT NOT NULL,
  created_at BIGINT NOT NULL,
  revoked_at BIGINT
);

CREATE INDEX IF NOT EXISTS idx_deck_invites_deck ON deck_invites (deck_id) WHERE revoked_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_deck_invites_token ON deck_invites (token) WHERE revoked_at IS NULL;
