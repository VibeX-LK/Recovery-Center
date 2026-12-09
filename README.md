# Recovery Center 3.0 — Private cloud backup

The 15-minute recovery workflow is a clearly identified simulation. Cloud Backup is a separate, real upload action. No WhatsApp or Telegram account access, deleted data recovery or encryption/decryption is performed. No background upload or automatic phone collection.

## Connect your own Supabase project
1. Create a dedicated project at https://supabase.com/dashboard.
2. Open SQL Editor, paste `setup.sql` in a new query, and Run. This creates a private bucket and an owner-scoped database table using row-level security.
3. In Authentication > Users, create your own email/password user. Disable public signups in Authentication settings if this is for your personal use. Never share this login.
4. Get the Project URL (`https://PROJECT.supabase.co`) and **publishable** API key (`sb_publishable_...`) from the project connection/API Keys settings. Edit the two empty strings in `cloud-config.js`. Never use a service-role/secret key or embed passwords.
5. Serve all the HTML, JS and SVG files together on HTTPS (e.g. GitHub Pages). For local development use `python -m http.server 8000`, then open `http://localhost:8000`.
6. Choose your own files, sign in to Cloud Backup, optionally enter your own WhatsApp number in international format, read and tick consent, then click **Upload selected files to cloud**. The progress bar increments only when a file and its database record have both been confirmed.
7. Click My backups to see the latest 100 records and download files. For deletion use the Supabase dashboard: delete the corresponding object via Storage, then the database record via Table Editor. Do not delete the storage object directly through SQL.

## Data and limits
- Each file can be up to 6 MiB (standard upload). Larger files need a resumable upload implementation. No file content is read by the recovery simulator.
- Phone number is optional, not verified, and saved per confirmed file. Account credentials are used for sign-in only. Session token is kept in memory and expires; sign in again after expiry or reload. No analytics or localStorage.
- Private storage is not end-to-end encrypted by this app. The project owner can access stored data. Only upload data you are authorized to store. For commercial use, provide an appropriate privacy policy, retention/deletion process, and access auditing before deployment.
- Upload and metadata insert are separate operations. A connection or database failure can leave a file in Storage without a record; the interface warns to inspect Storage before retrying. No fake upload success is displayed.
- No live project credentials were provided. Real cloud authentication, uploads, downloads and RLS must be verified with your project (including a second account attempting cross-account access) before production use.

Reference: https://supabase.com/docs/guides/storage/security/access-control and https://supabase.com/docs/guides/database/postgres/row-level-security
