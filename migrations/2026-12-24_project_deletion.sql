-- Lets a project be deleted without being mistaken for one that is closed.
-- Adds two empty columns to projects. Changes no existing records. Safe to run more than once.
-- Run in Supabase: SQL Editor > New query > paste > Run.

ALTER TABLE projects ADD COLUMN IF NOT EXISTS deleted_at TIMESTAMPTZ;
ALTER TABLE projects ADD COLUMN IF NOT EXISTS deleted_by UUID;  -- the signed-in user who deleted it

-- Tell the Supabase API about the new columns straight away
NOTIFY pgrst, 'reload schema';

-- To see deleted projects:
--   SELECT code, title, deleted_at FROM projects WHERE deleted_at IS NOT NULL;
-- To bring one back:
--   UPDATE projects SET deleted_at = NULL, deleted_by = NULL WHERE code = 'PUT-CODE-HERE';
