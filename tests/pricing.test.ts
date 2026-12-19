import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { test } from "node:test";
import { buyIxisUrl } from "../lib/apixis-wallet.ts";
import {
  CARD_BILLING_COPY,
  CLOSED_DEAL_FEE_BPS,
  ENTERPRISE_PLAN,
  IXIS_PER_USD,
  JOB_IXIS,
  LAUNCH_DATE,
  MONTHLY_PROMO_SKU,
  MONTHLY_STANDARD_SKU,
  PROMO_END,
  PROMO_THROUGH_LABEL,
  START_FEE,
  addOneUtcMonth,
  getMonthlyPrice,
  seatBuyReturnUrl,
  seatProductKey,
} from "../lib/renoxis/pricing.ts";

test("promo boundary switches the monthly price and SKU", () => {
  assert.ok(PROMO_END.getTime() > LAUNCH_DATE.getTime());
  const beforeLaunch = new Date(LAUNCH_DATE.getTime() - 1);
  const atLaunch = new Date(LAUNCH_DATE.getTime());
  const lastPromoMs = new Date(PROMO_END.getTime() - 1);
  const atEnd = new Date(PROMO_END.getTime());
  const after = new Date(PROMO_END.getTime() + 86_400_000);

  for (const now of [beforeLaunch, atLaunch, lastPromoMs]) {
    const price = getMonthlyPrice(now);
    assert.equal(price.phase, "promo");
    assert.equal(price.usd, 50);
    assert.equal(price.ixis, 5000);
    assert.equal(price.sku, MONTHLY_PROMO_SKU);
    assert.equal(seatProductKey("monthly", now), MONTHLY_PROMO_SKU);
  }
  for (const now of [atEnd, after]) {
    const price = getMonthlyPrice(now);
    assert.equal(price.phase, "standard");
    assert.equal(price.usd, 100);
    assert.equal(price.ixis, 10000);
    assert.equal(price.sku, MONTHLY_STANDARD_SKU);
    assert.equal(seatProductKey("monthly", now), MONTHLY_STANDARD_SKU);
  }
  assert.equal(seatProductKey("activate", atEnd), START_FEE.sku);
  assert.equal(START_FEE.ixis, 5000);
  assert.equal(START_FEE.usd, 50);
  assert.notEqual(MONTHLY_STANDARD_SKU, MONTHLY_PROMO_SKU);
});

test("one calendar month clamps short months", () => {
  assert.equal(
    addOneUtcMonth(new Date("2026-01-31T15:04:05.006Z")).toISOString(),
    "2026-02-28T15:04:05.006Z",
  );
  assert.equal(
    addOneUtcMonth(new Date("2026-03-31T00:00:00.000Z")).toISOString(),
    "2026-04-30T00:00:00.000Z",
  );
});

test("job prices, peg, and closed-deal share stay on the lock", () => {
  assert.equal(IXIS_PER_USD, 100);
  assert.equal(JOB_IXIS.email, 50);
  assert.equal(JOB_IXIS.offerLetter, 100);
  assert.equal(JOB_IXIS.propertyLookup, 0);
  assert.equal(JOB_IXIS.trackContact, 0);
  assert.equal(CLOSED_DEAL_FEE_BPS, 500);
});

test("enterprise tier is contact-sales only, with no price, Ixis, or SKU", () => {
  assert.equal(ENTERPRISE_PLAN.name, "Enterprise");
  assert.equal(ENTERPRISE_PLAN.audience, "for brokerages and their teams");
  assert.equal(ENTERPRISE_PLAN.priceLabel, "Contact sales");
  assert.equal("usd" in ENTERPRISE_PLAN, false);
  assert.equal("ixis" in ENTERPRISE_PLAN, false);
  assert.equal("sku" in ENTERPRISE_PLAN, false);
});

test("insufficient Ixis buy link returns to the seat screen", () => {
  const back = seatBuyReturnUrl("https://renoxis.dev", "monthly");
  assert.match(back, /billing=renew/);
  const buy = new URL(buyIxisUrl("renoxis", back));
  assert.equal(buy.pathname, "/buy");
  assert.equal(buy.searchParams.get("product"), "renoxis");
  assert.equal(buy.searchParams.get("return_url"), back);
  assert.match(seatBuyReturnUrl("https://renoxis.dev/", "activate"), /billing=activate/);
});

test("launch is midnight Central on 2027-04-01 and $100 starts 2027-10-01", async () => {
  assert.equal(LAUNCH_DATE.toISOString(), "2027-04-01T05:00:00.000Z");
  assert.equal(PROMO_END.toISOString(), "2027-10-01T05:00:00.000Z");
  assert.equal(PROMO_THROUGH_LABEL, "September 30, 2027");
  assert.equal(getMonthlyPrice(new Date("2027-10-01T04:59:59.999Z")).usd, 50);
  assert.equal(getMonthlyPrice(new Date("2027-10-01T05:00:00.000Z")).usd, 100);
  assert.equal(MONTHLY_STANDARD_SKU, "renoxis.agent.monthly.10000");
  const source = await readFile(new URL("../lib/renoxis/pricing.ts", import.meta.url), "utf8");
  assert.doesNotMatch(source, /TODO\(Awad\): set the real launch/);
  assert.match(CARD_BILLING_COPY, /Stripe Checkout/);
  assert.doesNotMatch(CARD_BILLING_COPY, /coming soon/i);
});

test("seat payment keeps Ixis redeem and adds Stripe Checkout", async () => {
  const purchase = await readFile(new URL("../lib/renoxis/seat-purchase.ts", import.meta.url), "utf8");
  assert.match(purchase, /seatProductKey\(input\.intent\)/);
  const pay = await readFile(new URL("../components/SeatPay.tsx", import.meta.url), "utf8");
  assert.match(pay, /Buy Ixis/);
  assert.match(pay, /CardCheckout/);
  assert.doesNotMatch(pay, /Coming soon/);
  assert.doesNotMatch(pay, /sk_live|sk_test|whsec_/);
  const prices = await readFile(new URL("../lib/renoxis/stripe-prices.ts", import.meta.url), "utf8");
  assert.match(prices, /STRIPE_PRICE_START_FEE/);
  assert.match(prices, /STRIPE_PRICE_MONTHLY_PROMO/);
  assert.match(prices, /STRIPE_PRICE_MONTHLY_STANDARD/);
  assert.match(prices, /getMonthlyPrice/);
  assert.match(prices, /PROMO_END/);
  assert.doesNotMatch(prices, /price_[A-Za-z0-9]{8,}/);
  assert.doesNotMatch(prices, /sk_live|sk_test|whsec_/);
});
