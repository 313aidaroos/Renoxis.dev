# Renoxis on the shared Ixis database

`renoxis_schema.sql` is every Renoxis table, function, policy and bucket, rebuilt from `supabase/*.sql` and `supabase/migrations/` and aimed at schema `renoxis` (plus `renoxis_private`). It was applied to the Wallet project (`kzneeksminozmhnqaaun`) on 2026-12-01 as migration `renoxis_shared_schema_20261201`. Free plan, nothing paid.

- Additive. Nothing in `public` is created or changed. No trigger on `auth.users`.
- RLS is on for all 13 tables. Customer roles see only their own rows.
- Old data is still in the paused project `loyjbfqpanskcecvpolt` and was not copied. It needs that project's backup.

To switch production (Awad said yes on 2026-12-09 — the flip itself happens in a guided session with him; runbook: db-switch prep PR of the same date):
1. Supabase > Wallet project > Settings > Data API > Exposed schemas: add `renoxis`.
2. Vercel `renoxis`, Production: `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` for the Wallet project, plus `SUPABASE_DB_SCHEMA=renoxis` and `NEXT_PUBLIC_SUPABASE_DB_SCHEMA=renoxis`.
3. Wallet project > Auth > Redirect URLs: `https://renoxis.dev/**`. (This said `renoxis.apixis.dev` until 2026-12-09, when Awad decided the canonical host is renoxis.dev.)
4. Merge, which redeploys.

With the schema variables unset, the app stays on `public` exactly as before.
