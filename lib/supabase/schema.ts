/**
 * Postgres schema that holds the Renoxis tables. Not a secret.
 * Unset means `public` (the old dedicated project). On the shared Ixis database
 * (Wallet project) the tables live in `renoxis`; set SUPABASE_DB_SCHEMA and
 * NEXT_PUBLIC_SUPABASE_DB_SCHEMA to `renoxis` there. The browser bundle only
 * sees the NEXT_PUBLIC_ name.
 */
export function supabaseDbSchema(
  env: Record<string, string | undefined> = process.env,
): string {
  const raw = (env.SUPABASE_DB_SCHEMA ?? env.NEXT_PUBLIC_SUPABASE_DB_SCHEMA ?? "public").trim() || "public";
  return /^[A-Za-z_][A-Za-z0-9_]*$/.test(raw) ? raw : "public";
}
