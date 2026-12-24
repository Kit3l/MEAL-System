-- Makes the API the only way to reach the data, so that roles cannot be bypassed.
-- Before this, any signed-in person could read and change most tables directly, and the
-- v_ views had no protection of their own. The app only uses the API, so nothing in it changes.
-- Changes no records. Safe to run more than once.

REVOKE ALL ON ALL TABLES    IN SCHEMA public FROM anon, authenticated;  -- includes views
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public FROM anon, authenticated;

-- The same for tables created later from the SQL Editor
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON TABLES    FROM anon, authenticated;
ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE ALL ON SEQUENCES FROM anon, authenticated;

NOTIFY pgrst, 'reload schema';
