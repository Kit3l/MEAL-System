-- Makes the API the only way to add, open or delete uploaded files, so that roles cannot be bypassed.
-- The app uses short-lived links from the API, which do not need these policies.
-- Deletes no files. Safe to run more than once.

DROP POLICY IF EXISTS "Authenticated users can upload attachments" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can read attachments"   ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete attachments" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can upload"             ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can read"               ON storage.objects;
DROP POLICY IF EXISTS "Authenticated users can delete"             ON storage.objects;
