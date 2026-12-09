import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { IXIS_SKU } from "../lib/renoxis/ixis.ts";
import { jobPayer } from "../lib/renoxis/office-access.ts";

/**
 * Solo Cixy drafts (Awad, 2026-12-09): a seat with no brokerage buys an email
 * draft or offer letter from their own Apixis Wallet at the advertised price.
 * A brokerage member's draft still bills the office Wallet, never the agent.
 * The money movement itself runs through chargeFromWallet → redeem(), whose
 * reserve → provision → capture safety contract is covered by
 * tests/redeem-safety.test.ts; this file locks the payer decision and the
 * route wiring (the house pattern for routes, as in office-access.test.ts).
 */

test("solo seat pays from their own Wallet; office member never pays personally", () => {
  const solo = jobPayer({
    inBrokerage: false,
    actorPayer: "solo@harbor.test",
    officeWalletOwner: null,
  });
  assert.deepEqual(solo, { kind: "personal", payer: "solo@harbor.test" });

  const member = jobPayer({
    inBrokerage: true,
    actorPayer: "agent@harbor.test",
    officeWalletOwner: "owner-apixis-sub",
  });
  assert.equal(member.kind, "office");
  if (member.kind === "office") assert.equal(member.payer, "owner-apixis-sub");

  const blocked = jobPayer({
    inBrokerage: true,
    actorPayer: "agent@harbor.test",
    officeWalletOwner: null,
  });
  assert.equal(blocked.kind, "blocked");
});

test("solo drafts charge the advertised prices", () => {
  assert.equal(IXIS_SKU.email_draft, 50);
  assert.equal(IXIS_SKU.offer_letter, 100);
});

test("draft route bills solo seats personally and office seats to the office", () => {
  const route = readFileSync(
    new URL("../app/api/cixy/draft/route.ts", import.meta.url),
    "utf8",
  );
  // Office path is still there, unchanged in kind.
  assert.match(route, /chargeOfficeJob\(\{/);
  assert.match(route, /brokerageId: office\.id/);
  // Solo path: no office id → personal Wallet charge for the same SKUs.
  assert.match(route, /chargePersonalJob\(\{/);
  assert.match(route, /if \(!officeId\) \{/);
  // The old hard stop is gone: a missing office no longer errors the draft.
  assert.doesNotMatch(route, /Choose an office to bill/);
});

test("personal charge runs the shared Wallet path with no payer override", () => {
  const billing = readFileSync(
    new URL("../lib/renoxis/office-billing.ts", import.meta.url),
    "utf8",
  );
  assert.match(billing, /export async function chargePersonalJob/);
  const start = billing.indexOf("export async function chargePersonalJob");
  const end = billing.indexOf("export function catalogCost");
  const helper = billing.slice(start, end);
  assert.match(helper, /chargeFromWallet\(/);
  assert.match(helper, /billedToOffice: false/);
  // No office owner resolution and no office spend log on the personal path.
  assert.doesNotMatch(helper, /resolveOfficeWalletOwner|recordOfficeSpend/);
});
