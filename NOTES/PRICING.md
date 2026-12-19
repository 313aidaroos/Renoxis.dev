# Pricing — Renoxis

**Date:** 2026-10-13  
**Status:** Locked by Awad  
**Code:** `lib/renoxis/pricing.ts` (pages, copy, and server charges read this file)

## Shared terms (all Apixis-family products)
- All paid plans renew monthly automatically.
- Customers pay by card OR with Ixis (100 Ixis = $1).
- Signups via Apixis ID get 1,000 Ixis and an agent sent into Apixis. That grant lives in the shared Wallet. Renoxis does not grant it.
- The shared Apixis.dev Stripe account sells Ixis packs and, on this site, the seat start fee and monthly plan. Price ids are env vars (`STRIPE_PRICE_START_FEE`, `STRIPE_PRICE_MONTHLY_PROMO`, `STRIPE_PRICE_MONTHLY_STANDARD`). Renoxis does not grant Ixis. Buy Ixis opens https://wallet.apixis.dev.

## Renoxis pricing
- $50 one-time start fee (5,000 Ixis). Wallet SKU `renoxis.activate` (exists today).
- Launch promo: $50/month (5,000 Ixis) from launch day through 2027-09-30 (end of Q3, Awad 2026-12-19), then $100/month (10,000 Ixis), renewing monthly.
- Launch day is 2027-04-01 at midnight Central (`2027-04-01T05:00:00.000Z`). Awad set 2027-01-01 on 2026-10-13 and moved the launch to Q2 2027 on 2026-12-19; April 1 is a default start of Q2 that he can change.
- The switch is automatic: `PROMO_END` is midnight Central on 2027-10-01 (`2027-10-01T05:00:00.000Z`), so the promo covers all of 2027-09-30, and `getMonthlyPrice(now)` picks the phase. Dates before launch still quote the launch rate. The $100/month price starts 2027-10-01.
- Promo monthly SKU: `renoxis.agent.monthly` (exists today at 5,000 Ixis).
- The 10,000 Ixis monthly SKU id is `renoxis.agent.monthly.10000`. Wallet Lead is publishing that id. Do not point it at `renoxis.agent.monthly`.
- Extra Cixy jobs: email 50 Ixis, offer letter 100 Ixis, property lookup free (0 Ixis — Awad, 2026-12-09; it saves typed facts only, no data source yet). Saving a contact is free.
- Brokerage: the office wallet pays for its agents' Cixy jobs. Apixis takes 5% of closed-deal fees (recorded as pending).
- Enterprise (added 2026-12-09, Awad): for brokerages and their teams — "Contact sales", custom terms, no fixed price, no Ixis amount, no SKU, no Stripe price. Display tier only (`ENTERPRISE_PLAN` in `lib/renoxis/pricing.ts`); billing code does not read it.

## Not done here
- Do not apply `supabase/migrations/20261006120000_brokerage_office_wallet.sql` to the live database until Awad says so.
- Do not merge or deploy this to production until Awad approves.
