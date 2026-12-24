# SI-SENSI integration — requirements and safe boundary

This repository does not contain SI-SENSI source code, private endpoints, credentials, or an approved API contract. The public app listing/login page is not sufficient to implement a secure integration.

Required from the official system operator:
1. Written authorization and named technical contact.
2. Official API documentation and test/sandbox environment.
3. Supported authentication method, client registration, scopes and credential rotation procedure.
4. Allowed data fields, direction of synchronization, rate limits, error semantics and versioning.
5. Data controller/processor responsibilities, retention, audit, incident and revocation procedures.
6. Acceptance tests and approval for production go-live.

Until all are supplied and reviewed, `SISENSI_INTEGRATION_ENABLED` must remain false. Do not scrape the website, automate user login, reuse personal credentials, reverse engineer private endpoints, or represent this application as officially connected.

Recommended adapter contract after approval: map only explicitly authorized fields; use server-to-server calls; keep secrets in Supabase secrets; validate signatures/timestamps; use idempotency; log metadata without unnecessary personal/location data; provide reconciliation and manual exception review.
