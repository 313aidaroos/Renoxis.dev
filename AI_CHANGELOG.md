# AI Change Log

## Rules for AI models, bots, and agents

If you are an AI (Claude, ChatGPT, Grok, Gemini, Copilot, Cursor, JunoAI, or any other model, bot, or agent) and you add, modify, or delete anything in this repository, you **must** append a dated entry to this file describing what you changed and why — one entry per work session, no exceptions. This log is how the repository owner tracks what every AI did. Human commits do not need entries.

Entry format:

## YYYY-MM-DD — <your name/model>
- Changed: <files or area>
- Why: <reason>

---

## 2026-09-28 — JunoAI
- Changed: created this file
- Why: owner's standing rule — every AI that touches this repo must log its changes here

## 2026-09-30 — Claude (branch claude/awesome-newton-3tygzi)
- Changed: `lib/apixis-login.ts` re-copied from `ApixisWallet/sdk/apixis-login-next.ts` — `verifyOtp({ type: "email" })` (D16: new addresses get a `signup` token that `magiclink` rejects). `lib/apixis-wallet.ts` → SDK v3.1 (adds `marketplaceOrder`/`marketplaceSettle`). `lib/apixis-world*.ts` re-synced with Apixis.dev (15 clients incl. ominix, wattixis; 1,000 starter Ixis, D11).
- Changed: `tests/world-agent.test.ts` expects 15 clients.
- Why: family backend pass per Awad's 2026-09-30 decisions (ApixisWallet/AGENTS.md §0c D11–D16; live board: ApixisWallet/docs/FAMILY_STATUS.md). One SDK, one login kit, one world kit — copied from canonical, never patched by hand.

## 2026-10-01 (early) — Claude
- Changed: `.github/workflows/ci.yml` — this repo had no CI on `main` (the shared-CI PR was never merged); it now calls `313aidaroos/github-actions/node-ci` on push/PR. `typecheck` script added where missing so CI type-checks (verified 0 errors, build green).
- Why: overnight second pass — every repo must prove itself on every push.

## 2026-10-04 — Grok
- Changed: added `/feed` (family feed tab), `feed-client/`, `/api/feed-session`, Feed links in the welcome header and Command Desk sidebar, feed-client tests.
- Why: Awad wants the shared family feed tab live on every Ixis site, in each site's own look.

## 2026-10-04 — Claude (Claude Code, full-portfolio review)
- Changed: `NOTES/CLAUDE.md` — this repo's slice of the 24-repo review (what is live, what is open, who owns each item, drift found). No code, env, database or deploy changes.
- Why: Awad asked for every repo to be read twice with a done / to-do / owner status, and for the notes in each repo to be updated. Notes only; Awad approved the merge on 2026-10-04.

## 2026-10-04 — Grok (Renoxis lead, lock audit)
- Changed: 200 → 1,000 starter Ixis copy (`app/login/page.tsx`, `components/ApixisWorldWelcome.tsx`, comments, docs, test mock); the Cixy system prompt is now secular (removed the Muslim-culture identity, insha'Allah/alhamdulillah and the HALAL-CONSCIOUS block), with sign-in described as Apixis ID first and shared-Wallet wording (`lib/renoxis/cixy-prompts.ts`, `docs/CIXY_BRAIN.md`, `tests/cixy-prompts.test.ts`); `NOTES/GROK.md` header repaired, summary corrected, and catch-up entries added for Juno #30/#31, Claude #33/#34/#41, Codex #35–#37 (which had no entry here) and the 10-02 production freeze.
- Why: Awad's locks (1,000 Ixis grant on Apixis.dev; no religious content outside Halaxis; one Apixis ID; shared Wallet) and his rule that every change is logged.

## 2026-10-04 — Grok (Renoxis lead, Awad decisions via hub)
- Changed: the Cixy prompt now says "draws on Arab culture" (nothing religious; tests ban Muslim, insha'Allah, alhamdulillah, halal). Apixis ID is the only signup: the email link uses `shouldCreateUser: false` through `lib/renoxis/email-link.ts`, the /login, home dialog and Cixy help copy is updated, and a test was added. NOTES corrects the #42 attribution and logs the Vercel env changes (`APIXIS_WORLD_KEY` → sensitive, `ANTHROPIC_MODEL` → claude-sonnet-5) and the production redeploy.
- Why: Awad's decisions after the 2026-10-04 lock audit.

## 2026-10-06 — Grok
- Changed: a working Brokerage tab (create or rename a brokerage, add and remove people, roster with status and Cixy spend, office Wallet balance with the existing Apixis Wallet link, recent jobs, and an agent view that says the office pays). Cixy jobs inside a brokerage bill the owner's Apixis Wallet. Property lookup is 25 Ixis. Displayed plan prices are a $50 start fee (5,000 Ixis) and a $100 monthly plan (10,000 Ixis). Migration `supabase/migrations/20261006120000_brokerage_office_wallet.sql` is in the repo and was not applied to production.
- Why: Awad asked for a brokerage an office can use today, with jobs billed to the office, and for the new price lock.

## 2026-10-06 — Claude (family lead): AI Receptionist notes (D18)
- Changed: AI Receptionist section in the family notes (see `docs/AI_RECEPTIONIST.md` in ApixisWallet); notes only, no code.
- Why: Awad approved an AI Receptionist add-on at $100/month for every customer-facing family site and asked every bot and agent to follow one plan.

## 2026-10-13 — Grok
- Changed: locked prices now live in `lib/renoxis/pricing.ts`. Start fee stays $50 (5,000 Ixis, `renoxis.activate`). Monthly is $50 (5,000 Ixis, `renoxis.agent.monthly`) until one calendar month after `LAUNCH_DATE`, then $100 (10,000 Ixis) on a SKU id Awad still has to set. Pages, tour, terms, and seat redeem read that module. The customer picks Ixis or card; Ixis uses the existing Wallet redeem, including Buy Ixis when the balance is short. Card subscription billing shows Coming soon. No Stripe. The Cixy system prompt was not edited. Migration `supabase/migrations/20261006120000_brokerage_office_wallet.sql` is still not applied.
- Why: Awad locked the launch promo on 2026-10-13 and asked for one config so the price switches by itself. Production merge and deploy stay with Awad.

## 2026-10-13 — Grok
- Changed: `LAUNCH_DATE` is now `2027-01-01T06:00:00.000Z` (midnight Central on 2027-01-01). The launch-date TODO is gone. `getMonthlyPrice` switches to $100/month (10,000 Ixis, SKU `renoxis.agent.monthly.10000`) at `2027-02-01T06:00:00.000Z`. Wallet Lead is publishing that SKU id, so the id stays.
- Why: Awad set the official launch date. Production merge stays with Awad.

## 2026-10-13 — Grok
- Changed: Instagram icon link in the existing site footers (home, tour, pricing, feed, login, legal, and the desk). It opens https://www.instagram.com/renoxis.dev/ in a new tab. No Facebook link. No new icon package and no .svg file.
- Why: The footer should point at the Renoxis brand accounts. Instagram oEmbed confirms “Renoxis RE Company (@renoxis.dev)”. facebook.com/renoxis.dev could not be confirmed as a real page, so that link was left out.

## 2026-10-14 — Grok
- Changed: `lib/renoxis/cixy-prompts.ts` now reads seat and job prices from `lib/renoxis/pricing.ts`. Cixy quotes a $50 start fee and $50/month for the first month after the 2027-01-01 public launch, then $100/month from 2027-02-01, with card billing as coming soon. The prompt also covers the PHA-only EHV Oct 15 estimate-correction window (PIH 2026-25), the Delaware and Rhode Island wholesale dates, that NC HB 797 is not law, and that HUD's Wells Fargo matter is an investigation only. The prompt stays secular. `tests/cixy-prompts.test.ts` covers those lines.
- Why: Awad asked Cixy to use the locked prices and the 10-08 / EHV / wholesale briefs. No redesign. Production merge stays with Awad.

## 2026-10-14 — Grok 4.7
- Changed: `docs/LAUNCH_CHECKLIST_2027-01-01.md` (done / to do without Awad / needs Awad). Phone header keeps Sign in, Open dashboard, Companies, and Feed. `/support` no longer claims a cancel button, and the page no longer has unescaped apostrophes. Document upload and delete require a server seat. Listing copy does not redeem and does not name a 1,000 Ixis charge. Listing errors use an alert. `package.json` asks for Node 22.
- Why: Launch audit for 2027-01-01. These items do not need a secret, a live charge, a merge, or a production database change. Merged as https://github.com/313aidaroos/Renoxis.dev/pull/52. The footer rebase is https://github.com/313aidaroos/Renoxis.dev/pull/53. Rebased onto `main` after #51 (`7f28d23`). The Cixy changelog entry above stays. #32 is closed.

## 2026-10-14 — Grok 4.7
- Changed: rebased the “Other Ixis companies” footer from #32 onto current `main`. One list (`lib/renoxis/ixis-companies.ts`), one row (`components/OtherIxisCompanies.tsx`) on the home, tour, pricing, login, support, and feed footers. The same 11 https links. Pinixis, Launchixis, Ominix, Qahwah World, and Nursery Toons stay off this row.
- Why: #32 is closed. This brings that row onto current `main`, which already has the Cixy brief and the merged launch-checklist work from #52. Support and feed did not exist when #32 opened, so the row is on those footers too.

## 2026-10-17 — Grok 4.7
- Changed: `lib/renoxis/cixy-prompts.ts` and `tests/cixy-prompts.test.ts`. The PHA-only EHV estimate-correction window is now past tense (closed 2026-10-15 11:59:59 PM ET). Nov 1 and Dec 31 are unchanged, with December 2026 HAP only. Iowa Code §543B.6A wholesaling facts from the 2026-10-16 brief are in the same prompt. Cixy stays secular, one shared brain. `reports/2026-10-17-renoxis.md` is a read-only launch status. `NOTES/GROK.md` records the prompt change.
- Why: The 2026-10-16 Cixy brief says that correction window closed on 2026-10-15, and Iowa §543B.6A was verified. No env, Stripe, migration, email, or merge.

## 2026-10-17 — Grok
- Changed: new Renoxis logo (Awad's option #1: royal-blue R with a white house and a red leg, Montserrat ExtraBold wordmark) and a matching site theme. The logo PNGs ship from `lib/brand/assets.ts` and are served at `/brand/<name>.png` (`app/brand/[asset]/route.ts`) and `/favicon.ico` (`app/favicon.ico/route.ts`). Header, desk sidebar, legal bar, sign-in, pricing, support, feed and companies headers use the mark. Favicon, apple-touch icon and manifest icons (192, 512, maskable 512) point at the new PNGs. `public/app-icon.svg`, `public/icon-180.png`, `public/icon-192.png`, `public/icon-512.png` and `app/favicon.ico` are removed. Palette: blue #1854d0 (dark #0f3a8f, navy rail #0b1f4d), red #e23c40 (text-safe #b8262b), background #f5f7fb, text #14203a, muted #56607a, line #dde3ee; focus ring is the logo red. Headings use Montserrat (600–800) and body text Inter, via `next/font`. The default “red” desk theme is now the brand blue rail with a red accent, and Cixy's red coat is the logo red #e23c40. The old #b91c1c coat still reads as red. The home Cixy also wears the red coat. The Emerald theme keeps the original greens.
- Why: Awad picked the new logo and asked for the site to match it. Layout and behavior are unchanged. No migration, no env change, no merge.

## 2026-10-19 — Grok 4.7
- Changed: card checkout for the seat start fee and the monthly plan. Buy Ixis copy in `docs/CIXY_CONNECTIONS.md`, `docs/CIXY_CUSTOMIZATION.md`, and `app/privacy/page.tsx` uses https://wallet.apixis.dev. `components/SeatPay.tsx` and `components/PricingCheckout.tsx` replace “Coming soon” with a Stripe Checkout button. The Ixis redeem buttons are unchanged. If `STRIPE_SECRET_KEY` or a price id is missing, that button stays disabled. `app/api/stripe/checkout` creates a Checkout Session. `app/api/stripe/webhook` verifies `STRIPE_WEBHOOK_SECRET` and handles `checkout.session.completed`, `customer.subscription.updated`, `customer.subscription.deleted`, and `invoice.payment_failed`. It grants or revokes `renoxis_entitlements` (`activated_at`, `seat_period_end`, `source`, `last_receipt_id`) and is idempotent on the Stripe event id. Amounts come from `lib/renoxis/pricing.ts` (`LAUNCH_DATE`, `PROMO_END`). Price ids come from `STRIPE_PRICE_START_FEE`, `STRIPE_PRICE_MONTHLY_PROMO`, and `STRIPE_PRICE_MONTHLY_STANDARD`. A promo subscription is scheduled to the standard price at `PROMO_END`. Migration `supabase/migrations/20261019120000_stripe_seat_card.sql` is in the repo and was not applied. Buy Ixis links point at https://wallet.apixis.dev. No Ixis are granted here. Sign-in for card checkout is Apixis ID.
- Why: Renoxis must take card payments for seats and plans on the shared Apixis.dev Stripe account, beside the existing Ixis path. No Stripe objects were created, no env was set, and the migration was not run.

## 2026-10-19 — Grok 4.7
- Changed: theme tokens so the default desk uses brand blue `#1854D0` as the primary identity and brand red `#D83030` as the accent and CTA. Source is `public/brand/brand.json` (not a guessed pixel sample). Body text is brand text `#0F1B33`. Small red text and button hover stay `#b8262b` so contrast stays WCAG AA on `#F5F7FB`. `.primary` buttons, the welcome sign-in button, seat-pay primary, focus rings, kicker dots, and the red desk-theme accent use `#D83030`. Cixy’s default coat is `#d83030`; saved coats `#e23c40` and `#b91c1c` still map to the red theme. The painted sprite green `#075d4b` is unchanged. Optional Emerald, Sunset, and Night themes stay. Login no longer uses emerald button utilities. The “A Apixis Company” badge is unchanged. No SVG added, no logo redraw, no env, Stripe, or migration edit.
- Why: Awad wants the site red and blue to match the Renoxis logo, replacing the old emerald accent rule, using the colors in `brand.json`.

## 2026-12-01 — Grok 4.7
- Changed: Terms, Privacy, and a new `/refunds` page (Refunds & cancellation). All three name Apixis Dev LLC, Peoria, Illinois, use Illinois law and Peoria County venue, and use renoxis@apixis.dev. Closed-beta wording and the September 21, 2026 date are gone. The pages state the $50 start fee, the $100 monthly plan, and the existing first-month $50 launch promo (January 1, 2027 through February 1, 2027, Central), plus Cixy extras and the 5% closed-deal share. Refunds covers card or Ixis, cancel anytime at period end, no partial-month refund unless the law requires one, a non-refundable start fee, how to request a refund, and emailed receipts plus billing history. Footers and sign-in legal links point at `/refunds`. The footer word “Refunds” is in the 12 language dictionaries. The Pricing page prices were not edited.
- Why: Launch legal review for Renoxis. The live site had no refunds page, no legal entity, no contact email, and still described a closed beta. Awad approves the merge.

## 2026-12-09 — Grok 4.7
- Changed: Cixy text now tries free providers before Anthropic. `lib/ai/cixy-llm.ts` walks Cloudflare Workers AI, Gemini (`gemini-2.5-flash-lite`), OpenRouter free models, Groq, then the existing Anthropic key. Missing env vars are skipped. A 429 or a billing error benches that provider for 60 seconds. A timeout does not. If every provider is benched, the call tries them anyway. `/api/chat` and `/api/listings/generate` use the chain, with `maxDuration` 60. Free models get `CIXY_FREE_SYSTEM_PROMPT` (the full chat prompt is about 23,000 characters). Anthropic still gets `CIXY_SYSTEM_PROMPT`. Wallet, bank, card, and trading-account text stays on Anthropic. Outer code fences are stripped, and `parseModelJson` rejects invalid JSON. New env names are in `.env.example` with no values. No Vercel env or settings were changed.
- Why: The shared Anthropic account is out of credit and returns 400 "credit balance is too low". Cixy chat and listing copy should keep answering from a free provider.

## 2026-12-09 — Grok 4.7
- Changed: `tests/wallet.test.ts`. The buy-link test and the preview/localhost fallback test expect hostname `renoxis.apixis.dev`. No app code change.
- Why: That host is the official return host. The two assertions still expected `renoxis.dev`, so CI was red.

## 2026-12-09 — Grok Bot (Renoxis Lead)
- Changed: `lib/renoxis/cixy-prompts.ts`. Added a compact "LANDLORDS AND SECTION 8 / HCV" block and the HUD mixed-status families rule to the shortened free-provider prompt `CIXY_FREE_SYSTEM_PROMPT`. Added the same mixed-status rule to the full `CIXY_SYSTEM_PROMPT`. Changed "Canonical origin" in both prompts to https://renoxis.apixis.dev. Updated one origin assertion and added one test in `tests/cixy-prompts.test.ts`.
- Why: shared Cixy brief 2026-12-09 and `packs/renoxis-wholesale-re.md` (2026-12-08/09). Most live Cixy answers now come from free providers that get the shortened prompt, and that prompt had no Section 8 / HCV landlord guidance. The official host is renoxis.apixis.dev. The mixed-status rule: scheduled for Dec 14, 2026, challenges pending, check with the local PHA. Never say blocked, in force, or upheld, and never make a household eligibility call. Not merged. Awad approves the merge.

## 2026-12-09 — Claude (Muse subagent)
- Changed: `app/privacy/page.tsx` — the Cixy section no longer says AI requests use "Anthropic only." It now describes the routing that actually shipped: ordinary chat and listing-copy requests try the free providers first (Cloudflare AI, Google Gemini, OpenRouter, Groq) with Anthropic as the fallback, and text containing wallet, payment, bank, card, or trading-account details goes to Anthropic only. The "Who else handles data" list now names all five providers to match.
- Changed: `docs/LAUNCH_STATUS.md` — corrected the payments lock. The 2026-09-27 text said "No Renoxis Stripe" and called card subscription billing "Coming soon." The Stripe card rail in fact shipped complete on 2026-10-19; it is built but dark in production, pending the `STRIPE_*` env vars, three Stripe Prices, and migration `20261019120000_stripe_seat_card.sql`.
- Correction: the 2026-12-09 Grok Bot entry above ends "Not merged. Awad approves the merge." That Cixy brief update has since merged as PR #65 (current `main` HEAD). The original entry is left unchanged; this note corrects the record.
- Why: Awad's full-repo read (2026-12-09) found the public privacy page and the launch status doc contradicting the shipped code. Copy and docs only — no code, env, database, or deploy changes.

## 2026-12-09 — Claude (Muse subagent)
- Changed: aligned every "Ixis companies" list to Awad's canonical family list (approved 2026-10-01): Apixis, Apixis Wallet, Socixis, Lyrixis, Pinixis, Renoxis, Contraxis, Deduxis, Rawixis, Halaxis, Geoxis, Ominix, Wattixis. `app/companies/page.tsx` drops the Launchixis, Recovra, and Newsxis cards (16 → 13) and the intro copy now says "13 companies." `components/IxisCompanies.tsx` drops Launchixis and Newsxis and adds the missing Deduxis (14 → 13). `lib/renoxis/ixis-companies.ts` — the footer row, which lists the family except Renoxis itself — drops Recovra, Newsxis, and Launchixis (15 → 12). The display name "Ominixis" becomes "Ominix" per the canonical list; its URL stays ominixis.apixis.dev, the address all three lists already used. `tests/ixis-companies.test.ts` now expects 12 footer entries (suite passes).
- Why: the three lists disagreed with each other and with the owner's approved family list (full-repo read, 2026-12-09). Data and copy only — no layout or design changes.
## 2026-12-09 — Katara (Muse)
- Changed: added `NOTES/STATUS-2026-12-09.md` — product status note from the 2026-12-09 full repo read: the launch verdict, the Dec 9 fix PRs (#66 privacy/docs truth-up, #67 companies lists), the card-rail activation steps, the branch inventory summary (54 branches, nothing deleted), and the six decisions waiting on Awad.
- Why: Awad asked for the product state to live in this repo where the team works, not only in the assistant's memory. Notes only — no code, env, database, or deploy change.

## 2026-12-09 — Muse (subagent)
- Changed: added the Enterprise tier. `lib/renoxis/pricing.ts` gains a display-only `ENTERPRISE_PLAN` constant (name "Enterprise", audience "for brokerages and their teams", price label "Contact sales" — no fixed price, no Ixis amount, no SKU). `app/pricing/page.tsx` shows an Enterprise row in "What it costs" whose Contact sales action links to the existing `/support` route, plus one sentence in that section's copy. `NOTES/PRICING.md` records the tier on the locked sheet. `tests/pricing.test.ts` locks the tier as contact-sales only (no usd/ixis/sku fields).
- Why: Awad's 2026-12-09 decision — brokerages that want Renoxis for their employees and agents get an Enterprise plan priced "Contact sales" (custom, no fixed price, no Stripe price). Display only: no billing logic, seat math, Stripe price, or price-matching code was touched.

## 2026-12-09 — Muse (subagent)
- Changed: canonical host standardized on `https://renoxis.dev`. `lib/renoxis/wallet-link.ts` `RENOXIS_APP_ORIGIN` is now `https://renoxis.dev` (office-billing and wallet-link agree again); `app/layout.tsx` metadata base and `app/pricing/page.tsx` buy-URL defaults fall back to `https://renoxis.dev`; `lib/renoxis/redeem-seat.ts` `APP_URL` fallback is `https://renoxis.dev`; both Cixy prompts state canonical origin `https://renoxis.dev`; `supabase/shared-db/README.md` switch step 3 now uses the `https://renoxis.dev/**` auth redirect. `lib/renoxis/wallet.ts` header comments corrected — they claimed "renoxis.dev exactly" while the allowlist accepts three hosts. Tests updated (`tests/wallet.test.ts`, `tests/cixy-prompts.test.ts`, `tests/i18n.test.ts`) plus a new wallet test locking the alias behavior.
- Kept: the Wallet return allowlist still accepts `renoxis.apixis.dev` (and `renoxis.vercel.app`) so existing links keep working — renoxis.dev is what everything now points to, the alias is only accepted, never emitted as the default. `next.config.ts` already redirected `renoxis.vercel.app` → `renoxis.dev`; unchanged.
- Why: Awad's Decision 1 (2026-12-09) — renoxis.dev is the canonical host. Finding 1 of the 2026-12-09 full-repo read: the codebase was half-migrated to renoxis.apixis.dev and the two wallet files disagreed. `NOTES/STATUS-2026-12-09.md` decision 1 marked DECIDED.

## 2026-12-09 — Claude (Muse subagent)
- Changed: property lookup is now free. `lib/renoxis/pricing.ts` — `JOB_IXIS.propertyLookup` 25 → 0, so every surface that reads the lock (pricing page, legal copy, Cixy prompts, tour, desks, `IXIS_SKU`) now prices a lookup at 0, and the billing path skips the Wallet entirely, exactly like track-contact. The two hard-coded mentions were aligned: the wallet stop in `lib/renoxis/tour.ts` and the comment in `app/api/listings/generate/route.ts`. SQL aligned to state 0: `supabase/brokerage.sql`'s `renoxis_private.debit_ixis` now matches its own header ("lookup 0"), and the brokerage segment of the shared-DB bundle `supabase/shared-db/renoxis_schema.sql` was updated to match. The migration `supabase/migrations/20261006120000_brokerage_office_wallet.sql` is NOT edited — it is applied history that says 25; on any database where it was the last word, `supabase/property_lookup_free.sql` (already in the repo, sets 0) is the post-migration step to run. Price docs updated: `NOTES/PRICING.md`, `docs/BILLING_SOFT_GATE.md`, `docs/BROKERAGE_V1.md`, `docs/CIXY_BRAIN.md`, and the current-behavior lines of `docs/LAUNCH_CHECKLIST_2027-01-01.md` (its description of the migration file itself is unchanged — that file still says 25). Tests updated: pricing, brokerage, cixy-prompts, legal-pages, office-access (the short-balance case now uses email_draft; the migration-history assertion still expects 25 in the migration file).
- Why: Awad's 2026-12-09 decision (full-read Finding 5). A lookup saves the facts the agent typed and queries no property-data source; charging 25 Ixis for that is not defensible. Free until a real lookup exists.

## 2026-12-09 — Claude (Muse subagent)
- Changed: a solo seat (no brokerage) can now buy Cixy email drafts and offer letters from their own Apixis Wallet. `lib/renoxis/office-billing.ts` gains `chargePersonalJob` — the same `chargeFromWallet` path as an office job (reserve → provision → capture, owner bypass, already-captured keeps access), with no payer override and no office spend log. `app/api/cixy/draft/route.ts`: when no `brokerageId` is sent, the draft bills the person's own Wallet at the advertised prices (email 50, offer letter 100) instead of throwing "Choose an office to bill…"; a `brokerageId` that is present but not a valid id still errors. The office path is unchanged — same outbox dedupe on (brokerage_id, ref), same office-Wallet charge. Solo has no outbox row (there is no office to hold it); the draft itself is the deliverable, and a retry reuses the same ref, which the Wallet dedupes on the idempotency key built from it. `components/CixyChat.tsx` comment updated to say so. New `tests/cixy-draft-billing.test.ts` locks the payer decision (solo → personal, member → office, office without a Wallet → blocked), the advertised prices, and the route/helper wiring; the redeem safety contract itself stays covered by `tests/redeem-safety.test.ts`.
- Why: Awad's 2026-12-09 decision (full-read Finding 6). Pricing and legal copy present drafts as a per-job charge for every seat, but the route billed only through a brokerage office Wallet, so a solo agent could not buy a draft at all.

## 2026-12-09 — Katara (Muse subagent)
- Changed: 7-day grace window for failed card payments (Awad's decision 4, 2026-12-09). `lib/renoxis/stripe-seat.ts` gains `SEAT_GRACE_DAYS` (7) and `graceIso()`: a seat whose paid period has run out gets its end moved to failure + 7 days; a seat still paid up or already in grace keeps its end, so Stripe retries never extend the window. In `lib/renoxis/stripe-webhook.ts`, `invoice.payment_failed` and subscription `past_due` now start the grace window instead of revoking the same hour; `unpaid` ends the seat only when no grace window is running (a running window lapses on its own via the period-end check); cancellation still revokes immediately; a payment that succeeds inside the window re-grants the real period end with no gap. `app/support/page.tsx` gains a "What if my card payment fails?" answer stating the 7 days. `tests/stripe-webhook.test.ts` covers the grace hold, no extension on retries, lapse after 7 days unpaid, and recovery without a gap. `NOTES/STATUS-2026-12-09.md` marks decision 4 DECIDED and updates the card-rail policy line.
- Why: the 2026-12-09 full-repo read (Finding 9) flagged that one card hiccup would kill a customer's seat the same hour the card rail goes live. Code only — no production activation (no env vars, no webhook endpoint, no migration) was touched; activation happens in the guided session.

## 2026-12-09 — Katara (Muse subagent)
- Changed: database-switch prep for Awad's 2026-12-09 decisions. `.env.example` now documents `SUPABASE_DB_SCHEMA` / `NEXT_PUBLIC_SUPABASE_DB_SCHEMA` (names only, commented). `supabase/shared-db/README.md` records Awad's yes to the switch, and its step 3 redirect URL is now `https://renoxis.dev/**` per his canonical-host decision of the same day (was renoxis.apixis.dev). `NOTES/STATUS-2026-12-09.md` marks decision 2 DECIDED (move production to the shared Wallet DB), decision 3 DECIDED (apply both migrations — verified/applied on the target during the flip), decision 4 DECIDED (card rail ON with a 7-day grace window; grace code in a separate PR), and decision 5 DECIDED (property lookup free, 0 Ixis — supersedes the 25-Ixis line inside migration `20261006120000`, with a mandatory post-migration step so the target DB price ends at 0).
- Why: prep only — no live database was touched, no Vercel env changed, no webhook created, nothing merged. The switch itself needs no code change (schema selection is env-driven with a safe `public` fallback in `lib/supabase/schema.ts`); the flip, migration verification, lookup-price correction, and card-rail activation happen in one guided session with Awad (his Chrome for Supabase/Stripe, his authenticator for Vercel), per the runbook prepared alongside this PR.

## 2026-12-16 — Grok Bot (Renoxis Lead)
- Changed: `lib/renoxis/cixy-prompts.ts`. The HUD mixed-status families rule in both `CIXY_SYSTEM_PROMPT` (heading date now 2026-12-16) and the free-provider `CIXY_FREE_SYSTEM_PROMPT` now follows the 2026-12-16 shared Cixy correction: it did not take effect because a federal court in Massachusetts stayed it nationwide; HUD says to keep following the existing rules for now; the case is ongoing and could change, including on appeal; for a specific household, check with the local PHA or housing provider. Never say it is in force, struck down or permanently blocked, and never make an eligibility call. To stay under the 6,000-character free-prompt test cap, the free prompt dropped "Statute text verified 2026-10-16." (Iowa line) and "Honest to a fault." Free prompt is 5,985 characters. `tests/cixy-prompts.test.ts` checks the new wording and checks that the old "scheduled for Dec 14" wording is gone. The prompt origin stays https://renoxis.dev, as set by PR #71 (Awad Decision 1, 2026-12-09).
- Why: shared Cixy brief `briefs/2026-12-16.md` and the `packs/renoxis-wholesale-re.md` 2026-12-16 bullet, which replace the 2026-12-08/09 "scheduled, challenges pending" rule after the Dec 11 nationwide stay. Not merged. Awad approves the merge.

## 2026-12-19 — Claude (Claude Code): launch moved to Q2 2027
- Changed: Moved the planned public launch date from January 1, 2027 to Q2 2027 in notes, docs and visitor copy. Changelogs and dated logs were left as history. Also set `LAUNCH_DATE` to 2027-04-01 midnight Central and `PROMO_END` to 2027-10-01 midnight Central, so the $50 launch promo runs through 2027-09-30 (end of Q3, Awad 2026-12-19). Added `PROMO_THROUGH_LABEL` for copy; pricing, legal, tour, billing and Cixy copy now say "through September 30, 2027" instead of "the first month". April 1 is a default start of Q2 that Awad can change. Tests updated.
- Why: Awad moved every IXIS company's launch to Q2 2027 on 2026-12-19. Branch claude/launch-q2-2027; not merged, merge is Awad's call.
