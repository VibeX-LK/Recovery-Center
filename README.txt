RECOVERY CENTER — PERSONAL BACKUP DASHBOARD

Copy dashboard.html, dashboard.css and dashboard.js into your existing V3.1 website folder (the one containing index.html and your configured cloud-config.js). Do not replace your existing files. No new SQL, API key or account is required. Start your existing local server and open http://127.0.0.1:8080/dashboard.html . Sign in using your existing private backup account.

The dashboard lists your own existing backup records and allows searching loaded records, date filtering, download and confirmed permanent deletion. The size shown is the sum of loaded backup record sizes, not actual project storage quota or total usage. Use Load more for older records. Upload remains in the existing V3.1 interface, with explicit consent. No actual recovery takes place. The dashboard does not collect new data or automatically upload files.

Live Supabase operations have not been tested from this environment. Try download and deletion only using an expendable backup. Deletion involves two cloud requests; if record removal fails after object removal, check the Supabase dashboard. Existing RLS, storage permissions and cloud configuration are unchanged.
