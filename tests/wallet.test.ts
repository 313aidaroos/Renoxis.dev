import assert from "node:assert/strict";
import { test } from "node:test";
import {
  APIXIS_WALLET_HOME,
  FALLBACK_WALLET_HREF,
  RENOXIS_APP_ORIGIN,
  allowlistedReturnUrl,
  studioReturnUrl,
  walletEntryUrl,
} from "../lib/renoxis/wallet.ts";

function returnTarget(href: string) {
  const url = new URL(href);
  const back = url.searchParams.get("return_url");
  assert.ok(back);
  return { url, back: new URL(back) };
}

test("buy link is /buy with product=renoxis and a studio return", () => {
  const href = walletEntryUrl();
  const { url, back } = returnTarget(href);
  assert.equal(APIXIS_WALLET_HOME, "https://wallet.apixis.dev");
  assert.equal(url.origin, "https://wallet.apixis.dev");
  assert.equal(url.pathname, "/buy");
  assert.equal(url.searchParams.get("product"), "renoxis");
  assert.equal(url.searchParams.get("origin"), null);
  assert.equal(back.origin, RENOXIS_APP_ORIGIN);
  assert.equal(back.hostname, "renoxis.dev");
  assert.equal(back.protocol, "https:");
  assert.equal(back.searchParams.get("board"), "Cixy Studio");
  assert.equal(FALLBACK_WALLET_HREF, href);
  assert.equal(studioReturnUrl(), back.toString());
});

test("only https://renoxis.dev is an allowlisted return", () => {
  const studio = allowlistedReturnUrl("https://renoxis.dev/dashboard");
  const parsed = new URL(studio);
  assert.equal(parsed.hostname, "renoxis.dev");
  assert.equal(parsed.pathname, "/dashboard");
  assert.equal(parsed.protocol, "https:");

  const withBoard = walletEntryUrl("https://renoxis.dev/dashboard");
  const { back } = returnTarget(withBoard);
  assert.equal(back.pathname, "/dashboard");
  assert.equal(back.searchParams.get("board"), "Cixy Studio");
});

test("preview, localhost, and other hosts fall back to Cixy Studio", () => {
  for (const bad of [
    "https://renoxis-preview.vercel.app/dashboard",
    "https://renoxis-git-main.vercel.app",
    "http://localhost:3000",
    "http://127.0.0.1:3000/",
    "https://evil.example",
    "http://evil.example",
    "javascript:alert(1)",
    "https://user:pass@renoxis.dev",
    "https://renoxis.dev:444/buy",
    "not a url",
    "",
  ]) {
    const { url, back } = returnTarget(walletEntryUrl(bad));
    assert.equal(url.pathname, "/buy");
    assert.equal(url.searchParams.get("product"), "renoxis");
    assert.equal(back.hostname, "renoxis.dev");
    assert.equal(back.protocol, "https:");
    assert.equal(back.port, "");
    assert.equal(back.searchParams.get("board"), "Cixy Studio");
  }
});

test("the renoxis.apixis.dev alias stays allowlisted as a return", () => {
  const alias = allowlistedReturnUrl("https://renoxis.apixis.dev/dashboard");
  const parsed = new URL(alias);
  assert.equal(parsed.hostname, "renoxis.apixis.dev");
  assert.equal(parsed.pathname, "/dashboard");

  const { back } = returnTarget(walletEntryUrl("https://renoxis.apixis.dev/dashboard"));
  assert.equal(back.hostname, "renoxis.apixis.dev");
  assert.equal(back.pathname, "/dashboard");
});
