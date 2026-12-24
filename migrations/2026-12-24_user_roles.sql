-- Gives each person a role in the MEAL System. Changes no existing records. Safe to run more than once.
-- Anyone without a row here can only view.

CREATE TABLE IF NOT EXISTS user_roles (
  user_id    UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  role       TEXT NOT NULL CHECK (role IN ('admin','me_officer','project_manager','field_officer','viewer')),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_by UUID
);

-- Only the API (which uses the service key) may read or change roles.
-- Without this, a signed-in person could make themselves an admin.
ALTER TABLE user_roles ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON user_roles FROM anon, authenticated;
GRANT ALL ON user_roles TO service_role;

NOTIFY pgrst, 'reload schema';

-- First admins: run this separately with the real addresses. Do not save them in this file.
-- Each person must already have an account under Authentication > Users.
--   INSERT INTO user_roles (user_id, role)
--   SELECT id, 'admin' FROM auth.users WHERE lower(email) IN ('first@example.org', 'second@example.org')
--   ON CONFLICT (user_id) DO UPDATE SET role = 'admin', updated_at = NOW();
-- After that, admins manage everyone else on the People page.
