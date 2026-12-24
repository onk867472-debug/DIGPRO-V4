# Deployment guide (staging first)

## Prerequisites
- GitHub repository private or access-controlled.
- Supabase project owned/authorized by the responsible institution.
- Supabase CLI and Docker installed on a trusted workstation.
- HTTPS domain and an approved privacy/security notice.

## Database
1. `supabase login`
2. `supabase link --project-ref YOUR_PROJECT_REF`
3. Inspect migration SQL and adapt organization tables/retention rules with the institution.
4. Apply to staging: `supabase db push`.
5. Create agency and org units using a trusted migration/administrative process.
6. Create Auth users, then assign `profiles` rows using a controlled admin-only process. Never allow public signup to self-assign privileged roles.

## Edge Function secrets
Set through Supabase Dashboard / CLI secret management:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY` (server-side only; never frontend, GitHub, logs, or client bundle)
- `ALLOWED_ORIGIN` (replace wildcard with the exact production origin)

Deploy: `supabase functions deploy attendance-validate` and `supabase functions deploy sisensi-adapter`.

## Before production
- Review RLS with at least two agency accounts and all roles.
- Add approved schedule enforcement, duplicate check-in/out constraints, idempotency keys, rate limits, retention policy, backup/restore, monitoring and alerting.
- Add MFA for administrators and secure account recovery.
- Perform penetration testing and independent privacy/security review.
- Confirm legal basis, notice, retention, access/correction process and official policy owner.
