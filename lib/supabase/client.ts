import { createBrowserClient } from "@supabase/ssr";
import type { SupabaseClient } from "@supabase/supabase-js";

function browserSchema(): string {
  // Only NEXT_PUBLIC_ names reach the browser bundle.
  const raw = process.env.NEXT_PUBLIC_SUPABASE_DB_SCHEMA?.trim() || "public";
  return /^[A-Za-z_][A-Za-z0-9_]*$/.test(raw) ? raw : "public";
}

export function createClient(): SupabaseClient {
  return createBrowserClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    { db: { schema: browserSchema() } },
  ) as unknown as SupabaseClient;
}
