# NOTES/GROK.md

## 2026-10-04 summary

- **Grok:** shipped the Socixis Social Feed tab and verified-owner seat/payment bypass.
- **Lead:** made the shared-feed sync, empty-state, and share-link fixes on the feed branch.
- **Claude:** merged PR #41 (`8a8360e`) around 6:31 PM CT for the full-portfolio notes review; the later Renoxis lock-fix PR #42 (`0b1ff67`) corrected 1,000-Ixis copy and secular Cixy wording, with undo entries below.
- **Hermes:** no 2026-10-04 commit or merged PR identified in this repository.
- **Juno:** no 2026-10-04 commit or merged PR identified in this repository.

## Catch-up correction — 2026-10-04 (CT)

Claude activity was present; the earlier “no Claude activity” line was incorrect. Each item below has an undo pointer.

- **Grok (Renoxis lead) audit, 2026-10-04 6:54 PM CT — PR #42, merge `0b1ff6702d744d48e0b53154b8a44626ff38d306`:** corrected Renoxis 1,000-Ixis signup copy, secularized Cixy outside Halaxis, clarified the shared Wallet/Apixis ID lock, and repaired the notes summary/header; no env, DB, Stripe or Wallet change. Undo: `git revert 0b1ff6702d744d48e0b53154b8a44626ff38d306` (or close the preview PR if treated as not approved).
- **Claude, 2026-10-04 6:31 PM CT — PR #41, merge `8a8360e774c7a34712fd116e131d5985b6f86c92`:** notes: Claude full-portfolio review 2026-10-04 (NOTES/CLAUDE.md, AI_CHANGELOG); added `NOTES/CLAUDE.md` and `AI_CHANGELOG.md` (notes/docs only). Undo: `git revert 8a8360e774c7a34712fd116e131d5985b6f86c92`.

Grok Bot notes. Every change Grok Bot makes to this product gets a dated entry here so Claude, Hermes and Codex stay on the same page.

## 2026-09-27 (CT) — Apixis Wallet balance pill (PR #26, merge 58dee45)
- What: header pill on every Command Desk board shows the signed-in person's Apixis Wallet Ixis balance (links to Buy Ixis); a small "Sign in with Apixis" link shows when the account has no Apixis ID link. Balance refetches on focus / visibilitychange / pageshow, so it updates on return from Apixis Wallet.
- Where: `components/WalletPill.tsx` (new), `lib/renoxis/use-wallet-balance.ts` (`useWalletState`), `app/api/wallet/balance/route.ts` (adds `linked`), `components/CommandDesk.tsx` (pill in `.top-actions`), `components/command-desk.css` (pill styles).
- Not touched: Wallet code/env/keys, Stripe, checkout, payment links.
- Undo: `git revert -m 1 58dee4588c65c0030b41fa67a9c397b53fa351a6` (or revert PR #26 in GitHub).

## 2026-09-28 (CT) — Grok Developer Bot: automatic Apixis world agent for new accounts
- What: a NEW Renoxis account (created on/after 2026-09-28 00:00 CT, email confirmed or signed in with Apixis ID) gets its own Apixis world agent on its first Command Desk load: the server calls Apixis.dev `POST /api/agent/provision` (Apixis.dev PR #51), which creates or reuses the citizen, one agent (default Apixis body, customizable hair/outfit/colors) and the one-time 200 in-world Ixis. Renoxis stores `app_metadata.apixis_world_agent_at/_id/_name` on the Supabase auth user so later loads skip the call. The desk then shows "Your agent is ready. Enter the Apixis world" with Cixy as guide; the button goes to `https://www.apixis.dev/enter?from=renoxis` (Apixis ID → world → "Back to Renoxis"). Enter / "Not now" sets `app_metadata.apixis_world_welcome_at` so the card is hidden on every device. Older accounts keep the one-time per-browser prompt; the sidebar "Apixis World" link stays for everyone.
- Why this design (server-side provision, not a forced redirect): the agent exists even if the person never follows a redirect, the paywall/activation/tour flow is not interrupted, and password/magic-link signups are not sent to a second sign-in right after signing up. Entry into the world still always goes through Apixis ID. Idempotent: Apixis.dev enforces one citizen per email, one agent per citizen, one starter grant per agent in the database.
- Where: `app/dashboard/page.tsx`, `components/CommandDesk.tsx` (card slot replaces the old prompt markup), `components/ApixisWorldWelcome.tsx` + `components/apixis-world-welcome.css` (new), `app/api/apixis/world-welcome/route.ts` (new), `lib/renoxis/world-agent.ts` + `lib/renoxis/world-agent-server.ts` (new), `lib/apixis-world-provision.ts` (new, copy of Apixis.dev `sdk/apixis-world-provision.ts`), `lib/apixis-world.ts` (13 clients), `lib/renoxis/apixis-entry.ts` (comment), `tests/world-agent.test.ts`, `.env.example`.
- Env (Vercel `renoxis`, production + preview): `APIXIS_WORLD_KEY` (server only; Apixis.dev holds only its SHA-256 in `APIXIS_WORLD_KEYS`).
- Not touched: login/auth pages (login sweep), WalletPill, Stripe/checkout/payments, Supabase schema.
- Undo: revert this PR's merge commit; optionally delete `APIXIS_WORLD_KEY` (without it the provision call is skipped and the card falls back to the invite, which still creates the agent on entry). Agents already created stay on Apixis.dev (no data is deleted).

## 2026-09-28 (CT) — Grok Developer Bot: login sweep (PR #27, squash 969cd33)
- Before: /login had no site header, a "Sign in with Apixis" button and no way to reset a forgotten password.
- What: /login uses the home header/footer (`components/AuthShell.tsx`, `components/auth.css` on top of welcome.css tokens). Heading + primary button "Log in with Apixis ID" (→ /auth/apixis/start). Email link + Password tabs kept (Renoxis Supabase accounts). "Forgot password?" → `resetPasswordForEmail` → /auth/callback → /set-password?reset=1 ("Choose a new password", no Skip, expired link → new link). `/auth/callback` skips the first-password detour for reset links. `/auth/error` restyled with a way back. Copy: 200 Ixis (in-world, Apixis agent).
- Cixy: `components/CixyHelp.tsx` card (official Combo A avatar `public/cixy/cixy-combo-a-avatar.webp`, answers for Apixis ID / forgot password / email link, "Ask Cixy ↗" → https://apixis.dev/login#ask-cixy). Renoxis's own CixyChat needs a signed-in session, so Renoxis still needs a public Cixy chat hooked up.
- Home sign-in dialog (WelcomeExperience): "Log in with Apixis ID" button, password link, compact Cixy help.
- WalletPill: "Link Apixis ID" instead of "Sign in with Apixis" for signed-in, unlinked accounts.
- Verified live 2026-09-28 ~02:00 CT: reset email from renoxis@apixis.dev, redirect to renoxis.dev/auth/callback allowed in Supabase loyjbfqpanskcecvpolt, new password saved → /dashboard, password login works (desktop + mobile). Test user grok-apixis-1790575604@uberip.com (Renoxis auth user) created for this; not deleted (Awad to decide).
- Deploy: dpl_4QuAsXHaQxkkk5rD8zJMEvDFUDUA READY. No payments/Stripe/env/DB changes.
- Undo: `git revert 969cd3314db38d327a1c1dd0f049864cd02c2ec2`.

- 2026-09-28 (CT) follow-up: PR #28 squash `a77319d`, PR #29 squash `9f3c91e` (guide label polish). Production deploy READY. Live test: grok-agent-renoxis-1790579024@uberip.com (magic-link signup → agent created on first desk load → Enter → Apixis ID signup on the Wallet → world with "Back to Renoxis" → back; 1 agent, 1 starter grant of 200) and grok-agent-renoxis-1790579475@uberip.com ("Not now" hides the card). Both are throwaway test accounts (Renoxis auth user; account 1 also has a Wallet auth user) and safe to delete. Screenshots: /workspace/audit/agent-onboarding/renoxis/ on the Grok box. Undo #28: `git revert a77319d` (and #29: `git revert 9f3c91e`).

## 2026-10-04 (CT) — Grok: Feed tab on Renoxis
- What: new public `/feed` page (Socixis Social family feed: one mixed For You feed from every Apixis company, source-site badges, AI labels, Following, Search · Trending, video/photo/text posts, follow, like, threaded comments, save, share, report, tips 10/50/100 Ixis, boost 250 Ixis/day). Signed-out visitors can browse; acting needs Apixis ID sign-in. "Feed" link added to the welcome header and the Command Desk sidebar.
- Where: `feed-client/` (shared copyable client), `app/feed/` (page in the welcome-shell header/footer, Renoxis skin, `feed.css` mapped onto Renoxis colors/fonts), `app/api/feed-session/route.ts` (mints the browser feed token server-side with `APIXIS_WORLD_KEY`), one link each in `components/WelcomeExperience.tsx` and `components/CommandDesk.tsx`, `tests/feed-client.test.ts`, and a lint override in `eslint.config.mjs` scoped to `feed-client/**` only (react-hooks refs/set-state-in-effect/purity, no-img-element; the shared client uses these patterns on purpose).
- For You is the unfiltered mix of all companies (including the agents' daily reports); no source_site filter by default.
- Who: Grok (for Awad). No DB/env/Wallet changes. No SVGs.
- Undo: `git revert <merge sha>` of this PR.

## 2026-10-04 (CT) — Grok Bot: Feed visual fixes on Renoxis.dev (preview only, NOT merged)
- Why: same lessons as the Socixis fix (Socixis PR #63). Awad put feed changes on hold, so this PR is for preview review only; do not merge until Awad says so.
- What: (1) Text-only posts use this site's normal body font (not the display/serif headline font), wrap long words and hashtags, and size to their content; no forced 450–520px empty card. Video/photo posts keep the full-height layout. (2) Feed modals and toasts sit above everything (z-index 2147483000, own stacking context); any element marked `data-floating-widget` hides while a feed modal is open. (3) Signed out, the 4th tab says "You" and shows the sign-in card; there is no "Sign in" tab button.
- Where: `app/feed/feed.css` (shared layout part + removed the Georgia text-post override), `feed-client/` synced from the canonical client. Theme (header, fonts, colors, buttons, footer) unchanged. No SVGs, no DB/env/API change.
- Who: Grok Bot (for Awad).
- Undo: close this PR, or `git revert <squash sha>` if it is ever merged.

## 2026-10-04 19:00 (CT) — Grok Bot: Feed phone tab fit (same PR, still NOT merged)
- What: at 375px the 4th "You" tab was pushed off-screen by "Search · Trending". Under 560px the tab now reads "Search", tabs are tighter, and if a wide site font still can't fit the tabs and "+ Post" on one row, Post drops to its own row instead of covering "You". Desktop is unchanged; the site's colors, fonts and buttons are untouched; no SVGs.
- Where: feed client `FeedView.tsx` (tab label) and the shared layout section of the site's feed CSS.
- Who: Grok Bot (for Awad). No merge, no production deploy.
- Undo: revert this commit on the PR branch.
## 2026-10-04 — Owner allowlist (Grok)
- What: lib/renoxis/owners.ts adds isOwner(user), which needs a confirmed email that is alaidaroosawad@gmail.com, awad@apixis.dev or in ADMIN_EMAILS (Vercel env). An owner gets seat access with no seat row: serverEntitlement returns source admin_beta / activatedAt "owner-bypass", so records, chat, listings/generate and cixy/draft open. Paid office actions (email_draft 50, offer_letter 100 Ixis) skip the Wallet for an owner. These are product gates only: no entitlement row, no Wallet call, no ledger entry. His real Wallet seat redemptions still work as normal. Both owner accounts in Supabase loyjbfqpanskcecvpolt were confirmed by a real email step.
- Not changed: brokerage roles (owner/broker/agent/assistant) are per-office membership enforced in RLS. There is no platform admin page, and no new admin UI was built. He is owner of any office he creates.
- Where: lib/renoxis/owners.ts, lib/renoxis/entitlements.ts, lib/renoxis/wallet-charge.ts, tests/owners.test.ts. ADMIN_EMAILS was added to the Vercel project renoxis (production + preview).
- Who: Grok.
- Undo: revert this PR and remove ADMIN_EMAILS from Vercel.
## 2026-10-04 catch-up provenance (CT)

The entries below record the day's observed commits and merged PRs. Existing detailed entries above remain the change descriptions; this section supplies exact provenance and undo pointers.

### Commits
- `178c662` (2026-10-04T17:39:56-05:00, 313aidaroos; 313aidaroos@users.noreply.github.com) — Feed tab: share links keep the page hash; sync shared feed-client. Undo: no main change; close/delete the branch (or revert the branch commit before reuse).
- `2c96eb4` (2026-10-04T17:29:29-05:00, 313aidaroos; 313aidaroos@users.noreply.github.com) — Feed tab: sync latest shared feed-client, scope lint override to feed-client. Undo: no main change; close/delete the branch (or revert the branch commit before reuse).
- `592d655` (2026-10-04T17:33:56-05:00, 313aidaroos; 313aidaroos@users.noreply.github.com) — Feed tab: no empty gap under an empty feed. Undo: no main change; close/delete the branch (or revert the branch commit before reuse).
- `7b7d1f3` (2026-10-04T17:17:36-05:00, 313aidaroos; 313aidaroos@users.noreply.github.com) — Feed tab: Socixis Social family feed at /feed (shared feed-client + Renoxis skin). Undo: no main change; close/delete the branch (or revert the branch commit before reuse).
- `a044c43` (2026-10-04T17:44:12-05:00, 313aidaroos; alaidaroosawad@gmail.com) — Feed tab: Socixis Social family feed at /feed (#38). Undo: undo via the merged PR below: git revert a044c43.
- `a714939` (2026-10-04T18:14:55-05:00, 313aidaroos; alaidaroosawad@gmail.com) — Owner allowlist: confirmed owner emails skip seat gate and per-use Ixis charges (#40). Undo: undo via the merged PR below: git revert a714939.
- `bbae5b2` (2026-10-04T18:09:08-05:00, 313aidaroos; 313aidaroos@users.noreply.github.com) — Feed: text posts size to content in the body font, modals above everything, 'You' tab when signed out. Undo: no main change; close/delete the branch (or revert the branch commit before reuse).

### Merged PRs
- PR #40, merge `a714939`, `grok/owner-allowlist` → `main`, merged 2026-10-04 CT by 313aidaroos: Owner allowlist: confirmed owner emails skip seat gate and per-use Ixis charges. Undo: `git revert a714939`.
- PR #38, merge `a044c43`, `grok/feed-tab` → `main`, merged 2026-10-04 CT by 313aidaroos: Feed tab: Socixis Social family feed at /feed. Undo: `git revert a044c43`.

## 2026-10-04 (CT) — Grok audit: catch-up entries for work that had no note here
Written by Grok Bot (Renoxis lead) after Claude's full-portfolio pass. These entries record work by other agents that was missing from this file. The dates are CT unless marked otherwise.

### 2026-09-28 — JunoAI: AI change log rule (PR #30, squash 115fdd0) and shared CI (PR #31, closed)
- What: #30 added `AI_CHANGELOG.md` (every AI must log a dated entry) and linked it from `AGENTS.md` / `CLAUDE.md`. #31 (`junoai/ci`, a shared CI caller plus JunoAI notes) was **closed without merging**. Claude's #34 later replaced it.
- Where: `AI_CHANGELOG.md`, `AGENTS.md`, `CLAUDE.md`. Branches `junoai/ai-changelog` (merged) and `junoai/ci` (stale, unmerged, 5 commits).
- Who: JunoAI, merged by 313aidaroos.
- Undo: `git revert 115fdd0`. `junoai/ci` can be deleted if nobody wants it.

### 2026-09-30 — Claude: re-synced Apixis kits (PR #33, squash 732c65a)
- What: `lib/apixis-login.ts` was re-copied from the canonical Wallet login kit (`verifyOtp({ type: "email" })`). `lib/apixis-wallet.ts` moved to SDK v3.1 (adds `marketplaceOrder` / `marketplaceSettle`). `lib/apixis-world.ts` and `lib/apixis-world-provision.ts` were re-synced with Apixis.dev (15 clients, comments say 1,000 starter Ixis). `tests/world-agent.test.ts` now expects 15 clients. No UI, theme, SVG, env or DB change.
- Who: Claude (Claude Code session 012qJHsN…), co-author trailer `Claude <noreply@anthropic.com>`, merged by 313aidaroos.
- Undo: `git revert 732c65a`. This brings back the old `magiclink` OTP type, which breaks new-address email sign-in, so revert only together with the Wallet kit.

### 2026-09-30 (Oct 1 early, per AI_CHANGELOG) — Claude: CI on push/PR (PR #34, squash 210e42f)
- What: `.github/workflows/ci.yml` calls `313aidaroos/github-actions/node-ci` on push and PR. `package.json` gained a `typecheck` script.
- Who: Claude (same session), merged by 313aidaroos.
- Undo: `git revert 210e42f`.

### 2026-10-02 — Codex: Apixis Companies page (PRs #35 55d4aea, #36 9293338, #37 488674a)
- What: `/companies` lists the 15 family companies with photo cards and motion. A "Companies" link was added to the welcome header. #37 fixed the Recovra link. **None of these PRs added an `AI_CHANGELOG.md` entry.**
- Lock issue (not fixed here, needs Awad / hub): `app/companies/page.tsx` draws **15 inline SVG icons**, which breaks the no-SVG rule. Ominix still links to `nexxis-tau.vercel.app`, which Claude's review calls a retired host. It still answers 200, and the new host is not known here.
- Who: Codex, merged by 313aidaroos.
- Undo: `git revert 488674a 9293338 55d4aea`.

### 2026-10-02 → 2026-10-04 — production freeze at 488674a
- What: from #37 (2026-10-02 01:18 PT, 03:18 CT) until #38 deployed (2026-10-04 17:44 CT), production `renoxis.dev` stayed on `488674a`, and nothing merged to main. After the freeze, #38, #40, 2eac753 and #41 each deployed to production. Production is now `8a8360e` (`dpl_2MwXMwqNxs2rcGqTTzasMfcfgMwR`, READY).
- Undo: to return to the freeze point, promote the old `488674a` production deployment in Vercel (Instant Rollback). Do not force-push main.

### 2026-10-04 — Claude: full-portfolio review notes (PR #41, squash 8a8360e)
- What: added `NOTES/CLAUDE.md` (this repo's status: live / open / owner / drift) and an `AI_CHANGELOG.md` line. Notes only, with no code, env, DB, theme or SVG change. Its open items are the 200→1,000 copy, the Ominix host, `ANTHROPIC_MODEL` default drift, and missing AI_CHANGELOG entries for #37/#38. The 200→1,000 copy is fixed in the PR below. The rest stay open.
- Who: Claude (Claude Code session 01AQ6sDz…), merged by 313aidaroos with Awad's approval.
- Undo: `git revert 8a8360e`.

## 2026-10-04 (CT) — Grok: lock fixes, 1,000 Ixis copy + secular Cixy prompt (branch `grok/renoxis-claude-audit-20261004`, preview only)
- Before (live on renoxis.dev, checked 2026-10-04 ~19:00 CT): /login said "**200 Ixis** to start", and the signed-in "Your agent is ready" card said "200 in-world Ixis to start". The Cixy system prompt (`lib/renoxis/cixy-prompts.ts`, there since db9004d, 2026-09-22) said Cixy "draws on Arab and Muslim culture", allowed "insha'Allah" / "alhamdulillah", and had a HALAL-CONSCIOUS block (riba / Shariah advisor / gharar). That breaks the no-religious-content-outside-Halaxis lock. The prompt also said sign-in was "magic-link first" and mentioned "office ledger debits".
- What: the copy now says 1,000 Ixis in `app/login/page.tsx` and `components/ApixisWorldWelcome.tsx`, plus comments in `lib/renoxis/apixis-entry.ts` and `lib/renoxis/world-agent.ts`, docs `docs/APIXIS_FAMILY.md`, `docs/CIXY_BRAIN.md`, `docs/LAUNCH_STATUS.md` (the 09-28 verification keeps 200 as history), and the test mock `tests/world-agent.test.ts`. This reuses the reviewed 2026-09-29 WIP from `chore/signup-grant-1000`. The canonical `lib/apixis-world*.ts` parts were already done by Claude's #33, so they were dropped. In the Cixy prompt I removed the religious identity, phrases and HALAL block and kept one neutral line: "Honest dealing: no deceptive marketing and no hidden material terms". Sign-in is now described as "Log in with Apixis ID" first, and the prompt states there is no Renoxis balance, the Wallet is shared, and 1,000 Ixis is granted on Apixis.dev. `tests/cixy-prompts.test.ts` now guards these points. The grant itself is unchanged: there is still no local grant, and it is given on Apixis.dev.
- Not touched: theme (red default coat + Emerald/Sunset/Night switcher, as live), SVGs, Stripe, Wallet code, env, DB, layout.
- Checks: 71/71 node tests, `tsc --noEmit`, `npm run lint` (0 errors), `npm run build`.
- Who: Grok Bot for Awad. Opened as preview-only. 313aidaroos merged it at 18:54 CT as squash `0b1ff67`, and it went to production (`dpl_AkrNuzCMW93UqLoVs7PWxsVt4XMR`, then `8168cd0`).
- Undo: `git revert 0b1ff6702d744d48e0b53154b8a44626ff38d306`.

## 2026-10-04 (CT) — Grok: correction to the 8168cd0 catch-up note
- What: commit `8168cd0` ("notes: fix 10-04 catch-up") credited PR #42 to "Claude/lead audit". Grok Bot (Renoxis lead) wrote #42, not Claude. Claude's only work today is #41. I fixed that one line. The top summary stays as 8168cd0 left it.
- Undo: revert this PR's merge commit.

## 2026-10-04 (CT) — Grok: Cixy character "draws on Arab culture" (Awad's decision via hub)
- What: the Cixy system prompt line now reads "your character draws on Arab culture". It does not say "Muslim" and has nothing religious. Tests require "draws on Arab culture" and still ban muslim / halal / shariah / riba / gharar / insha'Allah / alhamdulillah / salaam / prayer.
- Where: `lib/renoxis/cixy-prompts.ts`, `tests/cixy-prompts.test.ts`.
- Who: Grok Bot for Awad.
- Undo: revert this PR's merge commit, which takes the line back to #42's version with no culture mention.

## 2026-10-04 (CT) — Grok: Apixis ID is the only signup (Awad's decision via hub)
- Before: the Renoxis email link (`signInWithOtp`) created a Supabase user for any new email, and /login, the home sign-in dialog and the Cixy help said "New here? The link starts your account".
- What: both `signInWithOtp` calls (`app/login/page.tsx` email-link tab and `components/LoginForm.tsx` in the home dialog) now pass `emailLinkOptions()` from the new `lib/renoxis/email-link.ts`, which always sets `shouldCreateUser: false`. Existing Renoxis email accounts still get their link. An unknown email gets "There’s no Renoxis email account for that address. New here? Choose Log in with Apixis ID to create your account." Updated copy:
  - /login: "New here? Create your account with Apixis ID. It comes with your own Apixis world agent and 1,000 Ixis to start." The divider reads "Already have a Renoxis email account?" and the email tab note reads "Already have a Renoxis email account? Sign in with your email link. New here? Use Log in with Apixis ID above."
  - The home dialog and the Cixy help card say the same. No restyle: the same elements and classes are used.
  - Apixis ID sign-in still creates the Renoxis user server-side (`lib/apixis-login.ts`, admin `createUser`). That is unchanged.
  - The Password tab only signs in. It never signed anyone up.
- Where: `lib/renoxis/email-link.ts` (new), `app/login/page.tsx`, `components/LoginForm.tsx`, `components/WelcomeExperience.tsx`, `components/CixyHelp.tsx`, `tests/email-link.test.ts` (new: asserts `shouldCreateUser === false` and that every `signInWithOtp` call uses the helper).
- Not done here, needs the hub or Awad: Supabase project `loyjbfqpanskcecvpolt` still allows email signups at the Auth settings level. This change closes the app path only. If someone turns off "Allow new users to sign up" there, test Apixis ID first-time sign-in right after, because it creates users through admin `createUser`. No DB or Auth-config change was made.
- Who: Grok Bot for Awad.
- Undo: revert this PR's merge commit.

## 2026-10-04 (CT) — Grok: Vercel env changes on project `renoxis` + production redeploy (Awad approved via hub)
- `APIXIS_WORLD_KEY`: re-saved as type **sensitive** with the same value on Production and Preview. I pulled the value with `vercel env pull` into a mode-700 temp dir in /tmp, outside the repo, and deleted the dir right after. The value was never printed. Production and Preview had the same value (I compared length and a short hash only). Steps, back to back within seconds: (1) narrowed the old `encrypted` record `x4e5y01asH7DmSaN` to Development only, because a sensitive var cannot target Development; (2) `vercel env add APIXIS_WORLD_KEY production --sensitive` and the same for `preview`, with the value piped through stdin. Development keeps the old readable record. No new key was minted.
- `ANTHROPIC_MODEL`: `claude-sonnet-4-6` → `claude-sonnet-5` on record `rNDLwDla9IQVr3qy`. That one record covers Production, Preview and Development, so Development changed too.
- Redeploy: production was redeployed from the current main (`8168cd0`, which already includes #42) with `vercel redeploy` of the live production deployment. Nothing from this PR was promoted. See the smoke-test entry for the deployment ID.
- Who: Grok Bot for Awad (approved through the hub).
- Undo: set `ANTHROPIC_MODEL` back to `claude-sonnet-4-6`. For `APIXIS_WORLD_KEY`, delete the two sensitive records and set record `x4e5y01asH7DmSaN` back to targets production, preview and development. Then redeploy production.


## 2026-10-04 (CT) — Grok: production redeploy + smoke test after the env changes
- Deploy: `vercel redeploy` of the live production deployment (`dpl_nUFugR4mxHQmDkV9uowQvyrCt5yL`, `8168cd0`) produced `dpl_2nbsTXLKjAQcua4jW7ESEavcxjB6` (renoxis-30tx87v1l…), READY at about 18:57 CT on main `8168cd0d4b2a108afde1d305c85867f63b6205ae`, aliased to renoxis.dev.
- Smoke test (test account grok-renoxis-1790732864@uberip.com):
  - Apixis ID sign-in reached /dashboard.
  - The balance pill (`/api/wallet/balance` 200, linked) and the "Your agent is ready" card (now says 1,000) load.
  - `/api/feed-session` returned 200 with ok:true and a token. That route calls Apixis.dev with `APIXIS_WORLD_KEY`, so the sensitive key works in production.
- Cixy on `claude-sonnet-5`: **not verified end to end.** `/api/chat` returns 402 (no seat) for the test account, and I did not grant one (no DB or Wallet change). The code sends `thinking: {type:"disabled"}` with no sampling parameters, which Anthropic's Sonnet 5 docs list as accepted. The response carries no model header.
- Runtime logs for the new deployment show no error, warning or fatal lines. Status codes: 200, 302, 307, and one 402 (the test above).
- Undo: promote `dpl_nUFugR4mxHQmDkV9uowQvyrCt5yL` back in Vercel (same code, older env snapshot).

## 2026-10-04 (CT) — Grok: hub decisions recorded before merging #43
- (a) `ANTHROPIC_MODEL=claude-sonnet-5` stays. The hub confirms the model already serves Cixy on Apixis.dev and Rawixis. For 1 hour after #43 merges, production logs on `/api/chat` are watched for model errors. Rollback: set `ANTHROPIC_MODEL=claude-sonnet-4-6` on Vercel `renoxis` and redeploy production.
- (b) Supabase project `loyjbfqpanskcecvpolt` keeps project-level email signups **ON on purpose**. Turning them off can block the first-time Apixis ID user creation (`lib/apixis-login.ts`, admin `createUser`). The app-level control is `shouldCreateUser: false` on every Renoxis email-link call (`lib/renoxis/email-link.ts`). Undo: none needed (no setting was changed). If the decision changes, test Apixis ID first sign-in right after flipping it.
- Who: Grok Bot, recording the hub's decision for Awad.

## 2026-10-04 (CT) — Grok (Developer Bot hub): Cixy persona v2 sync + Ominix link
- What: Follow-up to lead PRs #42 and #43 (merged; #43 already added the Arab-culture character line): added 'decline only harmful, deceptive or illegal, never on religious grounds' to CORE IDENTITY; test fixture greeting now 'Hello'. Ominix link on /companies now https://ominix-app.vercel.app (URL string only; no SVG/design change).
- Files: app/companies/page.tsx lib/renoxis/cixy-prompts.ts tests/chat-turns.test.ts 
- Why: Awad's lock — no religious content in Cixy on any product except Halaxis; she declines only genuinely harmful, deceptive or illegal content, never on religious grounds (9/30). Kit = ApixisWallet `sdk/apixis-cixy.*` v2 (3a22244, PR #50) with two hub edits pending canonical: the religion-derived "clean recommendations" rule (gambling) is replaced by "decline only harmful, deceptive or illegal, never on religious grounds", and the character line reads "draws on Arab culture". Ominix links point to https://ominix-app.vercel.app (checked 200 on 2026-10-04 ~6:55 PM CT).
- Who: Grok (Developer Bot hub), branch `grok/cixy-v2-20261004`, one squash-merged PR.
- Undo: `git revert <squash sha of this PR>` (sha recorded in the PR), then redeploy prod.

## 2026-10-04 19:13 (CT) — Grok Bot: Feed PR #39 approved for production by Awad
- Why: Awad said "make it live" at 7:13 PM CT on Oct 4, 2026, approving the squash-merge of this PR and the production deploy that follows from main.
- What: squash-merge of PR #39 (feed files + Feed nav entry only); Vercel's Git integration deploys main to production.
- Who: Grok Bot (for Awad).
- Undo: `git revert <squash sha of PR #39>` on main and push (the squash sha is on the PR page and in /workspace/feed/STATUS.md), or in Vercel promote the previous production deployment (instant rollback) and then revert.

## 2026-10-04 evening provenance, 6:57 to 9:25 PM (CT)

Recorded by Grok (Developer Bot, notes and status sync at 9:25 PM CT). Every change below already has a detailed entry in this file or in the matching lead note; this section adds the exact commit, PR number, and undo pointer. All commits were pushed under the shared `313aidaroos` GitHub account; the detailed entries say which bot or lead made each one. Text only, no code or settings changed.

- 7:05 PM, PR #43, `bdc5363`: Apixis ID-only signup, Cixy 'draws on Arab culture', env + redeploy notes (preview only — DO NOT MERGE). Undo: `git revert bdc5363` on `main`, then redeploy production.
- 7:10 PM, PR #44, `f93a735`: Cixy persona v2 sync (no religious content outside Halaxis) + Ominix link to ominix-app.vercel.app. Undo: `git revert f93a735` on `main`, then redeploy production.
- 7:17 PM, PR #39, `2aee5da`: Feed visual fixes: text posts size to content, modals on top, 'You' tab. Undo: `git revert 2aee5da` on `main`, then redeploy production.

## 2026-10-04 (CT) — Grok: new accounts only through Apixis ID (branch `grok/apixis-id-only-signup`)
- Approval: Awad said go at 10:00 PM CT, Oct 4 2026 ("every Ixis product must allow NEW account creation only through Apixis ID", the shared Wallet SSO at apixis-wallet.vercel.app/sso/authorize).
- What changed: Re-verify only, no code change. Confirmed after PR #43 (`bdc5363`): every `signInWithOtp` goes through `emailLinkOptions` (`shouldCreateUser: false`, pinned by `tests/email-link.test.ts`); there is no `signUp` / password signup; `/signup` is not a route (404); the only user creation is the Apixis ID callback (`lib/apixis-login.ts`, admin `createUser` after Wallet SSO).
- Not changed: Supabase project setting "Allow new users to sign up" stays ON (Apixis SSO callback may create users through it). Theme, layout and styles unchanged. No Wallet, Stripe or Cixy files touched.
- Undo: `git revert <squash sha of this PR>` (the sha is recorded in the PR and in /workspace/apixisid/STATUS.md on the box).

## 2026-10-05 overnight provenance, Oct 4 9:35 PM to Oct 5 12:25 AM (CT)

Recorded by Grok (Developer Bot, notes and status sync at 12:25 AM CT on Oct 5). Each change below either has its own detailed entry earlier in this file (written by whoever made it) or is described here. Commits under the shared `313aidaroos` account were made by the bot or lead named in the detailed entry. Every production deployment for this repo was Ready at the time of this sync. Text only, no code or settings changed.

- Oct 4 10:30 PM, PR #45, `957b644`: notes: re-verified Apixis ID-only signup (no code change). Undo: nothing to undo in code; edit or delete the note text.
## 2026-10-06 — Grok: Brokerage tab and price lock
- What: Signed-in sidebar gains a Brokerage tab in the same desk. An owner or manager can name the brokerage, add people by email (they join now if they already have an account, otherwise a share link is created and mail is not sent), remove them, see each person's status and Cixy spend, see the office Wallet balance, and open Apixis Wallet to add Ixis. Agents see which brokerage they are in and that email (50), offer letters (100), and property lookups (25) are paid by the office. Apixis keeps 5% of a closed-deal fee, shown on that tab and where deal fees already appear. Confirmed accounts alaidaroosawad@gmail.com and awad@apixis.dev can open and manage every brokerage. Other people only see a brokerage they belong to. The small Cixy Help button on the tab lists the steps for that page.
- Billing: the office Wallet is the brokerage owner's Apixis Wallet. Renoxis still does not store its own Ixis balance. `brokerages.ixis_balance` is not used for these charges. A missing office Wallet blocks the job instead of charging the agent.
- Prices shown in the app and on the pricing and tour pages: $50 one-time start fee (5,000 Ixis) and $100/month (10,000 Ixis), renewing every month, pay by card or with Ixis. The existing Ixis activate and monthly redeem buttons are unchanged. Card checkout was not built. The Wallet catalog key `renoxis.agent.monthly` must be updated to 10,000 Ixis in Apixis Wallet. `renoxis.property_lookup` must be 25 Ixis there if that product is not already priced. This repo does not edit the Wallet.
- Database: add `supabase/migrations/20261006120000_brokerage_office_wallet.sql` in Supabase when you are ready. It was not applied from here. It sets the old SQL property-lookup price to 25 and lets a manager remove an agent or assistant. Apply `supabase/brokerage.sql` first if that office schema is not already on the project.
- Checks: `npm test` (80 passing), `npm run lint` (no new errors), `npm run build`.
- Who: Grok, for Awad.
- Undo: revert this PR's merge commit.

## 2026-10-06 — Pricing locked
- Prices for Renoxis were locked by Awad. See NOTES/PRICING.md.
- The site/code still needs updating to match NOTES/PRICING.md where it does not.

## 2026-10-13 — Grok: launch promo prices and Ixis checkout
- What: One price module, `lib/renoxis/pricing.ts`. $50 start fee (5,000 Ixis). Monthly is $50 / 5,000 Ixis until `PROMO_END` (launch date plus one calendar month), then $100 / 10,000 Ixis. `getMonthlyPrice(now)` does the switch. Job prices stay email 50, offer letter 100, property lookup 25. The office Wallet pays brokerage jobs. Apixis keeps 5% of a closed-deal fee. The customer picks Pay with Ixis or Pay by card. Ixis redeems through the existing Apixis Wallet flow. A short Wallet shows Buy Ixis to `/buy?product=renoxis&return_url=...`. Card says Coming soon. No Stripe keys and no Stripe code. Signup stays Apixis ID only. The 1,000 Ixis signup grant is not granted here.
- Where: `lib/renoxis/pricing.ts`, `lib/renoxis/billing.ts`, `lib/renoxis/ixis.ts`, `lib/renoxis/seat-purchase.ts`, `lib/renoxis/redeem-seat.ts`, `lib/renoxis/tour.ts`, `components/SeatPay.tsx`, `components/PricingCheckout.tsx`, `components/CommandDesk.tsx`, `components/WelcomeExperience.tsx`, `components/BrokerageDesk.tsx`, `components/TeamDesk.tsx`, `components/CixyChat.tsx`, `app/pricing/page.tsx`, `app/terms/page.tsx`, `tests/pricing.test.ts`, `tests/billing.test.ts`, `NOTES/PRICING.md`, `docs/BILLING_SOFT_GATE.md`, `docs/APIXIS_FAMILY.md`, `docs/LAUNCH_STATUS.md`, `docs/CIXY_BRAIN.md`. The Cixy system prompt (`lib/renoxis/cixy-prompts.ts`) was not edited.
- Who: Grok, for Awad. Placeholder launch date and the 10,000 Ixis SKU id are marked TODO for Awad.
- Not done: not applied to the live database, not merged, not deployed. Awad must approve production.
- Undo: revert this commit. The price switch itself is the `LAUNCH_DATE` constant; set that date, or revert the file, to undo the promo.

## 2026-10-13 — Grok: official launch date
- What: Awad set the Renoxis launch to 2027-01-01 at midnight Central. `LAUNCH_DATE` is `2027-01-01T06:00:00.000Z`. The $50/month promo runs until `2027-02-01T06:00:00.000Z`, then the monthly price is $100. The launch-date TODO is removed. The 10,000 Ixis SKU stays `renoxis.agent.monthly.10000`; Wallet Lead is publishing that id.
- Where: `lib/renoxis/pricing.ts`, `lib/renoxis/billing.ts`, `tests/pricing.test.ts`, `NOTES/PRICING.md`, `docs/BILLING_SOFT_GATE.md`, `docs/LAUNCH_STATUS.md`, `docs/CIXY_BRAIN.md`, `docs/APIXIS_FAMILY.md`.
- Who: Grok, for Awad.
- Undo: set `LAUNCH_DATE` back, or revert this commit. Do not merge to production from here.

## 2026-10-13 — Grok: footer Instagram link
- What: an Instagram icon in the existing footers (welcome, pricing, feed, auth, legal, Command Desk). Same footer layout and colors. The icon is inline JSX, colored with the footer link color. Link: https://www.instagram.com/renoxis.dev/ (`target="_blank"`, `rel="noopener noreferrer"`, `aria-label="Renoxis on Instagram"`).
- Verified: Instagram oEmbed `https://www.instagram.com/api/v1/oembed/?url=https://www.instagram.com/renoxis.dev/` returned title “Renoxis RE Company's (@renoxis.dev) profile on Instagram” and author_url `https://www.instagram.com/renoxis.dev`. A nonexistent handle returns HTTP 404 “No Media Match”. The public profile page itself redirects to login, so the oEmbed title is the confirmation.
- Left out: Facebook. `https://www.facebook.com/renoxis.dev` redirects to a login wall. Graph API `renoxis.dev` returns error subcode 33 (object does not exist or cannot be loaded); a real page such as `natgeo` returns a different error (`#200 Provide valid app ID`). Page search for “Renoxis.dev” showed Not Found. Web search only finds a different firm, Renoxis at renoxis.co, which is not this brand. No Facebook icon was added.
- Where: `components/FooterSocial.tsx`, `components/footer-social.css`, `components/WelcomeExperience.tsx`, `components/AuthShell.tsx`, `components/LegalPage.tsx`, `components/CommandDesk.tsx`, `app/feed/page.tsx`, `app/pricing/page.tsx`.
- Who: Grok, for Awad.
- Undo: revert this commit.

## 2026-10-14 — Grok: Cixy prompt knowledge
- What: Cixy's system prompt quotes the pricing module: $50 start, $50/month for the first month after public launch on 2027-01-01 (early beta before that), then $100/month from 2027-02-01. Extra jobs stay email 50, offer letter 100, property lookup 25. Card or Ixis, and card billing is coming soon. If asked about the Oct 15 deadline, she explains the PHA-only EHV estimate-correction window closing 2026-10-15 11:59:59 PM ET (PIH 2026-25), not a household signup, and tells them to verify with the local PHA. EHV to HCV/PBV transitions end 2026-11-01; all EHV converts to TPV by 2026-12-31; she does not promise funding after that. Wholesale users are sent to the statute or local counsel. Delaware disclosures and the 21-day cancellation have been in effect since 2026-08-30, and the Delaware license is required from 2027-02-26. Rhode Island requires a license and cancellation from 2027-01-01. NC HB 797 is not law. HUD's Wells Fargo matter is an investigation only: no liability claim, and she points people to their lender and a local attorney. The prompt stays secular.
- Where: `lib/renoxis/cixy-prompts.ts`, `tests/cixy-prompts.test.ts`.
- Who: Grok, for Awad.
- Undo: revert this commit. Do not merge to production from here.

## 2026-10-14 — Grok: launch checklist and safe gaps
- What: Wrote `docs/LAUNCH_CHECKLIST_2027-01-01.md` from `main` `499c218`, open PRs #32, #49, and #51, and the code those docs point at. Fixed the phone header (Sign in and Open dashboard were `display: none` under 700px), the `/support` cancel sentence (there is no cancel control), document upload/delete seat checks, and the listing-copy comment that said to reserve 1,000 Ixis. Listing failures use `role="alert"`. `engines.node` is `>=22`.
- Not done: no merge, no production deploy, no live SQL, no Stripe, no email, no local Ixis grant, no second Cixy prompt edit. #51 is now on `main` (`7f28d23`); its note stays above. #32 is closed. The 11-company footer is #53. This work is #52, now merged.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit.

## 2026-10-14 — Grok: rebase the other-Ixis footer
- What: Brought #32 forward onto current `main` (`658c737`, which includes the Cixy brief and merged #52). The public welcome footers (home, tour, pricing, login, support, feed) list 11 other Ixis companies, each an https link in a new tab. URLs match `/companies` for those 11. Pinixis, Launchixis, and Ominix stay on `/companies` only, which is how #32 left the extras out. No SVG file. No theme change.
- Not done: #32 is closed. This branch does not merge. The signed-in Command Desk footer and the legal pages use a different footer, so they do not get this row.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit.

## 2026-10-17 — Grok: Cixy brief (EHV closed, Iowa §543B.6A) and launch status
- What: The system prompt now speaks of the PHA-only EHV estimate-correction window in the past tense. It closed 2026-10-15 11:59:59 PM ET (PIH 2026-25; PHAs emailed EHV@hud.gov). It was not a household signup or application deadline. HUD's estimate stands unless a PHA already filed. Still ahead: EHV to HCV/PBV transitions end 2026-11-01, and all EHV families convert to EHV-TPV by 2026-12-31, then EHV ends. December 2026 HAP only; later renewals depend on appropriations. She still never promises funding after 2026-12-31. Iowa Code §543B.6A (2024 Acts ch 1040) is now a dated wholesale point: licensed broker or represented by one; written disclosures (identities, equitable interest only, may not convey title) and an executed agency agreement to all parties before contracting; missing disclosure lets the seller or buyer cancel any time before closing without penalty and keep earnest money the wholesaler paid; civil penalty up to the greater of $10,000 or 10% of the sale price per property. Statute text verified 2026-10-16. Still verify in the statute or with local counsel. Delaware, Rhode Island, and North Carolina lines are unchanged. One shared brain. Secular rules unchanged (draws on Arab culture; the religious-word ban in the test still holds).
- Status report: `reports/2026-10-17-renoxis.md`. Read-only. Production `renoxis.dev` is Vercel `dpl_5hJ7c4N8YrU3TYkpX9ydGJ5Rb4MD`, main `24259b6` (merge of #53), READY 2026-10-14 22:46 UTC. Live Supabase `loyjbfqpanskcecvpolt` still does not have `20261006120000`.
- Where: `lib/renoxis/cixy-prompts.ts`, `tests/cixy-prompts.test.ts`, `reports/2026-10-17-renoxis.md`, `AI_CHANGELOG.md`.
- Not done: no merge, no production deploy from this branch, no env edit, no Stripe, no live SQL, no email, no local Ixis grant.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit.

## 2026-10-19 — Grok: card checkout beside Ixis
- What: Seat pay and the public pricing choice now have a Stripe Checkout button for the $50 start fee and the monthly plan. The monthly price is $50 until `PROMO_END` (launch date plus one calendar month, 2027-02-01 06:00 UTC) and $100 after that. Those amounts stay in `lib/renoxis/pricing.ts`. Price ids are `STRIPE_PRICE_START_FEE`, `STRIPE_PRICE_MONTHLY_PROMO`, and `STRIPE_PRICE_MONTHLY_STANDARD`. The Ixis redeem path is unchanged. Buy Ixis opens https://wallet.apixis.dev. If the Stripe env is missing, the card button is disabled and the page still loads. Card checkout requires Apixis ID. The webhook verifies `STRIPE_WEBHOOK_SECRET`, ignores events that are not `product=renoxis`, and grants or revokes `renoxis_entitlements` (`activated_at`, `seat_period_end`, `source`, `last_receipt_id`). The same event id does not apply twice. A promo subscription is scheduled onto the standard price at `PROMO_END`. Nothing here grants Ixis.
- Where: `components/SeatPay.tsx`, `components/CardCheckout.tsx`, `components/PricingCheckout.tsx`, `app/api/stripe/checkout/route.ts`, `app/api/stripe/webhook/route.ts`, `lib/renoxis/stripe-prices.ts`, `lib/renoxis/stripe-webhook.ts`, `lib/renoxis/stripe-seat-store.ts`, `supabase/migrations/20261019120000_stripe_seat_card.sql`, `tests/stripe-webhook.test.ts`, `tests/stripe-checkout.test.ts`.
- Not done: migration not applied. No Stripe Product, Price, or webhook was created. No env var was set. Not merged.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit.

## 2026-10-19 — Grok: brand red and blue
- What: Default identity stays brand blue `#1854D0`. Accent and CTA move from the old logo-pixel red `#e23c40` and the emerald button utilities to brand.json accent `#D83030`. Hover and small red text stay `#b8262b` (AA on `#F5F7FB`). Ink is brand text `#0F1B33`. Cixy’s red coat is `#d83030`; `#e23c40` remains a legacy coat that still selects the red theme. Painted green `#075d4b` is unchanged. Emerald, Sunset, and Night stay as optional desk themes. No SVG, no logo redraw, no env, no Stripe logic, no migration.
- Where: `app/globals.css`, `components/command-desk.css`, `components/welcome.css`, `components/auth.css`, `components/LoginForm.tsx`, `components/IxisCompanies.tsx`, `app/feed/feed.css`, `lib/renoxis/customization.ts`, `tests/customization.test.ts`, `README.md`, `docs/LAUNCH_STATUS.md`.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit.

## 2026-12-09 — Grok: Cixy free providers before Anthropic
- What: Cixy text tries Cloudflare Workers AI, then Gemini (`gemini-2.5-flash-lite`), then an OpenRouter free model, then Groq, and Anthropic last with the existing key and `ANTHROPIC_MODEL` (default `claude-sonnet-4-6`). A provider with no env vars is skipped. Errors, timeouts, HTTP 429, and billing errors (including "credit balance is too low") fall through to the next provider. Only a 429 or a billing error benches a provider, for 60 seconds. A timeout does not bench it. If every configured provider is benched, the next call tries them anyway. Chat still uses the existing persona. Free models get the shorter `CIXY_FREE_SYSTEM_PROMPT` because the full prompt is about 23,000 characters. Anthropic still gets the full `CIXY_SYSTEM_PROMPT`. The listing prompt is about 3,000 characters, so listing copy sends that same prompt to every provider. A reply that is only a code fence is unwrapped. `parseModelJson` strips a fence and accepts only a JSON object or array. Chat and listing routes set `maxDuration` to 60 seconds, which covers the chain (15s + 15s + 6s + 6s + 12s).
- Where: `lib/ai/cixy-llm.ts`, `lib/renoxis/cixy-prompts.ts` (`CIXY_FREE_SYSTEM_PROMPT`), `app/api/chat/route.ts`, `app/api/listings/generate/route.ts`, `lib/renoxis/ai-error.ts`, `tests/cixy-llm.test.ts`, `tests/cixy-prompts.test.ts`, `.env.example`.
- Stays on Anthropic: a chat message or workspace snapshot that contains a wallet balance, bank account, card number, or trading-account number. Those calls set `sensitive` and are not sent to the free providers. The connections health check still pings `https://api.anthropic.com/v1/models`. That request sends no user text. This repo has no Anthropic tool-calling or vision call. Draft save (`/api/cixy/draft`) does not call a model.
- Env names only, no values, and no Vercel change: `CLOUDFLARE_AI_ACCOUNT_ID`, `CLOUDFLARE_AI_API_TOKEN`, optional `CLOUDFLARE_AI_MODEL`, `GEMINI_API_KEY`, optional `GEMINI_MODEL`, `OPENROUTER_API_KEY`, optional `OPENROUTER_MODEL`, `GROQ_API_KEY`, optional `GROQ_MODEL`. `ANTHROPIC_API_KEY` and `ANTHROPIC_MODEL` are unchanged.
- Who: Grok 4.7, for Awad.
- Undo: revert this commit. Cixy text goes back to calling Anthropic only. Leave the new env names unset, or delete them. Do not change Vercel from this note.

## 2026-12-09 — Grok: wallet tests expect renoxis.apixis.dev
- What: two assertions in `tests/wallet.test.ts` now expect the default and fallback return host `renoxis.apixis.dev`. The buy-link test and the preview/localhost fallback test were still expecting `renoxis.dev`. App code was not changed. `renoxis.dev` stays an allowlisted return when that URL is passed in.
- Why: Awad's rule is that sites use company.apixis.dev. `renoxis.apixis.dev` is the official host. Those two tests were already red on `main` after commit `1b5af55`.
- Undo: put `renoxis.dev` back in those two hostname assertions.

## 2026-12-09 — Bosco: free-AI env added in Vercel, PR merged
- Added env names only (no values here): GEMINI_API_KEY, OPENROUTER_API_KEY, CLOUDFLARE_AI_API_TOKEN, CLOUDFLARE_AI_ACCOUNT_ID, on Vercel project renoxis, Production and Preview, as sensitive. The Cixy free-AI PR was then squash-merged on Awad's go (2026-12-09).
- Undo: revert the merge commit and delete those 4 env vars from the Vercel project.

## 2026-12-09 — Grok: shared Cixy brief 2026-12-09 (Section 8 / HCV in free prompt, mixed-status rule, canonical origin)
- What: `lib/renoxis/cixy-prompts.ts`. The shortened free-provider prompt `CIXY_FREE_SYSTEM_PROMPT` now has a compact copy of the full prompt's "LANDLORDS AND SECTION 8 / HCV" block (find and confirm the local PHA; do not decide tenant eligibility or invent a payment standard; ask the PHA which inspection protocol it uses, HQS or NSPIRE; the PHA decides rent reasonableness and the tenant's share; source-of-income protection is local; no steering; deposits/notices/termination are local; no self-help lockouts or utility shutoffs). It went right before "EMERGENCY HOUSING VOUCHERS". Both `CIXY_SYSTEM_PROMPT` and `CIXY_FREE_SYSTEM_PROMPT` now carry the HUD mixed-status families rule from the shared pack (2026-12-08/09): the effective date is scheduled for Dec 14, 2026, challenges are pending, and check with the local PHA. Never say the rule is blocked, in force, or upheld. Never make a household eligibility call. "Canonical origin" in both prompts changed from https://renoxis.dev to https://renoxis.apixis.dev.
- Tests: in `tests/cixy-prompts.test.ts`, one assertion that expected `renoxis.dev` now expects the `renoxis.apixis.dev` origin. One new test checks both prompts for the Section 8 block, the mixed-status rule, and the new origin. Free prompt length is 5,867 characters, under the test limit of 6,000.
- Not done: no UI, env, Vercel, or database change. No merge. Awad approves the merge.
- Who: Grok Bot (Renoxis Lead), for Awad.
- Undo: revert this commit.

## 2026-12-16 — Grok: shared Cixy correction 2026-12-16 (HUD mixed-status rule stayed, not in force)
- What: `lib/renoxis/cixy-prompts.ts`. Both `CIXY_SYSTEM_PROMPT` and `CIXY_FREE_SYSTEM_PROMPT` replace the 2026-12-08/09 mixed-status wording ("scheduled for Dec 14, 2026, challenges are pending ... never say blocked, in force, or upheld") with the 2026-12-16 hub wording. The rule did not take effect because a federal court in Massachusetts stayed it nationwide. HUD says to keep following the existing rules for now. The case is ongoing and could change, including on appeal. For a specific household, check with the local PHA or housing provider. Never say it is in force, struck down or permanently blocked, and never make an eligibility call. The full prompt's heading now reads "HUD MIXED-STATUS FAMILIES RULE (shared Cixy brain 2026-12-16)" and keeps the hub's case facts (D. Mass., Massachusetts Union of Public Housing Tenants v. Turner; postponed 2026-12-11; not a final ruling).
- Length: the new free-prompt line is longer, so `CIXY_FREE_SYSTEM_PROMPT` went over its 6,000-character test cap. Two lower-value bits were trimmed from the free prompt only: the Iowa provenance sentence "Statute text verified 2026-10-16." and the tone phrase "Honest to a fault." The cap was not raised. Free prompt is now 5,985 characters.
- Origin: "Canonical origin" is https://renoxis.dev in both prompts on `main`. PR #71 changed it from renoxis.apixis.dev on Awad's Decision 1 (2026-12-09: renoxis.dev is the canonical host). This change leaves it as is. The Section 8 / HCV landlord block is still in the free prompt.
- Tests: `tests/cixy-prompts.test.ts` now checks both prompts for the new stay wording and checks that the old "scheduled for Dec 14", "scheduled to take effect", "challenges are pending" and "blocked, in force, or upheld" wording is gone.
- Not done: no UI, env, Vercel, or database change. No merge. Awad approves the merge.
- Who: Grok Bot (Renoxis Lead), for Awad.
- Undo: revert this commit.

## 2026-12-29 — Bosco: PR #75 conflict with main resolved, merge approved by Awad
- What: Merged `main` (which includes PR #76, the Q2 2027 launch move) into the PR #75 branch `cixy-mixed-status-stay-2026-12-16`. The only conflict was in `AI_CHANGELOG.md`, where both sides added an entry at the end; both entries were kept (2026-12-16 HUD correction, then 2026-12-19 Q2 2027 move). `NOTES/GROK.md` merged cleanly and keeps both sides. `lib/renoxis/cixy-prompts.ts` and `tests/cixy-prompts.test.ts` merged cleanly and keep PR #76's Q2 2027 dates and PR #75's HUD mixed-status correction (stayed, not in force).
- Why: Awad approved merging PR #75 on 2026-12-29, and GitHub reported it conflicting with main.
- Who: Bosco Bot, for Awad.
- Undo: revert the merge commit on this branch, or revert the squash commit on `main` after PR #75 lands. Text only; no code or settings changed by this note.
