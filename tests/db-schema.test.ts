import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { supabaseDbSchema } from "../lib/supabase/schema.ts";

test("schema defaults to public when unset", () => {
  assert.equal(supabaseDbSchema({}), "public");
  assert.equal(supabaseDbSchema({ SUPABASE_DB_SCHEMA: "  " }), "public");
});

test("schema reads the server name first, then the browser name", () => {
  assert.equal(supabaseDbSchema({ SUPABASE_DB_SCHEMA: "renoxis" }), "renoxis");
  assert.equal(supabaseDbSchema({ NEXT_PUBLIC_SUPABASE_DB_SCHEMA: "renoxis" }), "renoxis");
  assert.equal(
    supabaseDbSchema({ SUPABASE_DB_SCHEMA: "renoxis", NEXT_PUBLIC_SUPABASE_DB_SCHEMA: "other" }),
    "renoxis",
  );
});

test("schema rejects anything that is not a plain identifier", () => {
  assert.equal(supabaseDbSchema({ SUPABASE_DB_SCHEMA: "renoxis; drop" }), "public");
  assert.equal(supabaseDbSchema({ SUPABASE_DB_SCHEMA: "1abc" }), "public");
});

test("every Supabase client passes the schema", () => {
  for (const file of ["lib/supabase/server.ts", "lib/supabase/client.ts", "lib/supabase/admin.ts", "lib/renoxis/google.ts"]) {
    assert.match(readFileSync(file, "utf8"), /db: \{ schema: /, file);
  }
});

test("shared-DB SQL stays inside renoxis and never touches public or auth.users triggers", () => {
  const sql = readFileSync("supabase/shared-db/renoxis_schema.sql", "utf8");
  const code = sql.split("\n").filter((l) => !l.trim().startsWith("--")).join("\n");
  assert.doesNotMatch(code, /\bpublic\.[a-z_]/);
  assert.doesNotMatch(code, /create trigger[^;]*on auth\.users/i);
  assert.match(code, /create table if not exists renoxis\.renoxis_records/);
});
