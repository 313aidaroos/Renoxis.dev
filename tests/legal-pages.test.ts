import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import {
  LEGAL_ACTIVATION,
  LEGAL_CANCEL,
  LEGAL_COUNSEL,
  LEGAL_EMAIL,
  LEGAL_ENTITY,
  LEGAL_HOW_TO_REQUEST,
  LEGAL_LAW,
  LEGAL_OPERATOR,
  LEGAL_PARTIAL,
  LEGAL_PLACE,
  LEGAL_RECEIPTS,
  legalPriceParagraph,
} from "../lib/renoxis/legal.ts";
import { LAUNCH_DATE, PROMO_END } from "../lib/renoxis/pricing.ts";

const read = (path: string) => readFile(new URL(path, import.meta.url), "utf8");

test("legal copy names the entity, Illinois venue, and one contact email", () => {
  assert.equal(LEGAL_ENTITY, "Apixis Dev LLC");
  assert.equal(LEGAL_PLACE, "Peoria, Illinois");
  assert.equal(LEGAL_EMAIL, "renoxis@apixis.dev");
  assert.match(LEGAL_OPERATOR, /Apixis Dev LLC, Peoria, Illinois/);
  assert.match(LEGAL_LAW, /laws of the State of Illinois/);
  assert.match(LEGAL_LAW, /Peoria County, Illinois/);
  assert.match(LEGAL_COUNSEL, /in force/);
  assert.doesNotMatch(LEGAL_COUNSEL, /not yet in effect|to be confirmed/i);
  assert.match(LEGAL_CANCEL, /cancel at any time/);
  assert.match(LEGAL_CANCEL, /end of the current paid period/);
  assert.match(LEGAL_PARTIAL, /partial month/);
  assert.match(LEGAL_ACTIVATION, /activation fee/);
  assert.match(LEGAL_ACTIVATION, /not refundable unless the law requires/);
  assert.match(LEGAL_HOW_TO_REQUEST, new RegExp(LEGAL_EMAIL));
  assert.match(LEGAL_RECEIPTS, /emailed receipt/);
  assert.match(LEGAL_RECEIPTS, /billing history/);
  assert.match(LEGAL_RECEIPTS, /card charge/);
  assert.match(LEGAL_RECEIPTS, /Ixis charge/);
});

test("legal prices keep the $50 start fee, the $100 month, and the launch promo", () => {
  const during = legalPriceParagraph(new Date(LAUNCH_DATE.getTime()));
  assert.match(during, /one-time start fee is \$50 \(5,000 Ixis\)/);
  assert.match(during, /\$100 a month \(10,000 Ixis\)/);
  assert.match(during, /\$50 launch promo \(5,000 Ixis\)/);
  assert.match(during, /January 1, 2027/);
  assert.match(during, /February 1, 2027/);
  assert.match(during, /pay by card or with Ixis/);
  assert.match(during, /100 Ixis = \$1/);
  assert.match(during, /email drafts are 50 Ixis/);
  assert.match(during, /offer letters are 100 Ixis/);
  assert.match(during, /property lookups are 25 Ixis/);
  assert.match(during, /keeps 5% of a closed-deal fee/);

  const after = legalPriceParagraph(new Date(PROMO_END.getTime()));
  assert.match(after, /monthly plan is \$100 a month \(10,000 Ixis\)/);
  assert.doesNotMatch(after, /launch promo/);
});

test("terms, privacy, and refunds share the entity block and drop closed-beta blanks", async () => {
  const pages = ["../app/terms/page.tsx", "../app/privacy/page.tsx", "../app/refunds/page.tsx"];
  for (const page of pages) {
    const source = await read(page);
    assert.match(source, /LegalIntro/);
    assert.match(source, /LegalLaw/);
    assert.doesNotMatch(source, /closed beta|CLOSED BETA|to be confirmed|not yet in effect/i);
  }
  const terms = await read("../app/terms/page.tsx");
  const privacy = await read("../app/privacy/page.tsx");
  const refunds = await read("../app/refunds/page.tsx");
  assert.match(terms, /href="\/refunds"/);
  assert.match(privacy, /href="\/refunds"/);
  assert.match(refunds, /Refunds & cancellation/);
  assert.match(refunds, /LEGAL_CANCEL/);
  assert.match(refunds, /LEGAL_PARTIAL/);
  assert.match(refunds, /LEGAL_ACTIVATION/);
  assert.match(refunds, /LEGAL_RECEIPTS/);
  const shell = await read("../components/LegalPage.tsx");
  assert.match(shell, /Apixis Dev LLC, Peoria, Illinois/);
  assert.match(shell, /href="\/refunds"/);
  assert.match(shell, /translate="no"/);
  assert.doesNotMatch(shell, /CLOSED BETA|September 21, 2026/);
});

test("public footers link the refunds page", async () => {
  const files = [
    "../components/WelcomeExperience.tsx",
    "../components/AuthShell.tsx",
    "../components/CommandDesk.tsx",
    "../components/LoginForm.tsx",
    "../app/pricing/page.tsx",
    "../app/support/page.tsx",
    "../app/feed/page.tsx",
    "../app/login/page.tsx",
  ];
  for (const file of files) {
    const source = await read(file);
    assert.match(source, /href="\/refunds"/, file);
  }
});
