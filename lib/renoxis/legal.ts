/**
 * Launch legal copy for Terms, Privacy, and Refunds.
 * Prices come from pricing.ts so the pages stay on the same schedule as checkout.
 * 100 Ixis = $1. This module does not charge anyone.
 */

import {
  IXIS_PER_USD,
  JOB_IXIS,
  LAUNCH_DATE,
  PROMO_END,
  START_FEE,
  closedDealFeeLabel,
  formatIxis,
  getMonthlyPrice,
} from "./pricing.ts";

export const LEGAL_ENTITY = "Apixis Dev LLC";
export const LEGAL_PLACE = "Peoria, Illinois";
export const LEGAL_EMAIL = "renoxis@apixis.dev";
export const LEGAL_UPDATED = "December 1, 2026";

export const LEGAL_OPERATOR =
  "Renoxis is operated by Apixis Dev LLC, Peoria, Illinois.";

export const LEGAL_LAW =
  "These pages are governed by the laws of the State of Illinois, USA. Disputes are handled in the state or federal courts located in Peoria County, Illinois.";

export const LEGAL_COUNSEL =
  "Counsel review of these pages is ongoing. The text on this page is in force.";

export const LEGAL_ENGLISH =
  "The English text of this page is the governing version.";

export const LEGAL_RECEIPTS =
  "Every charge gets an emailed receipt and a permanent record on the account’s billing history. A card charge is receipted by email from Stripe Checkout, and Renoxis stores the receipt reference with the seat. An Ixis charge is kept on that account’s Apixis Wallet history at https://wallet.apixis.dev, which is the billing history for Ixis. Renoxis does not store card numbers and does not keep its own Ixis balance.";

export const LEGAL_CANCEL =
  "You can cancel at any time by emailing renoxis@apixis.dev. Cancellation takes effect at the end of the current paid period, and you keep access until then.";

export const LEGAL_PARTIAL =
  "We do not refund a partial month unless the law requires a refund.";

export const LEGAL_ACTIVATION =
  "The one-time start fee (the activation fee) is not refundable unless the law requires a refund. Ixis already spent on a completed Cixy job are not refundable unless the law requires a refund.";

export const LEGAL_HOW_TO_REQUEST =
  "To request a refund or to dispute a charge, email renoxis@apixis.dev with the account email, the date, the amount, whether the charge was by card or with Ixis, and the receipt id if you have it. A cardholder may also dispute the charge with the card issuer.";

const central = new Intl.DateTimeFormat("en-US", {
  timeZone: "America/Chicago",
  month: "long",
  day: "numeric",
  year: "numeric",
  hour: "numeric",
  minute: "2-digit",
  timeZoneName: "short",
});

/** Same dollars and Ixis as pricing.ts and the live Pricing page. */
export function legalPriceParagraph(now = new Date()) {
  const monthly = getMonthlyPrice(now);
  const standard = getMonthlyPrice(PROMO_END);
  const monthlySentence =
    monthly.phase === "promo"
      ? `The monthly plan is $${standard.usd} a month (${formatIxis(standard.ixis)} Ixis). For the first month from launch, from ${central.format(LAUNCH_DATE)} until ${central.format(PROMO_END)}, the monthly plan is a $${monthly.usd} launch promo (${formatIxis(monthly.ixis)} Ixis). After that window the plan is $${standard.usd} a month.`
      : `The monthly plan is $${monthly.usd} a month (${formatIxis(monthly.ixis)} Ixis).`;
  return [
    `The one-time start fee is $${START_FEE.usd} (${formatIxis(START_FEE.ixis)} Ixis).`,
    monthlySentence,
    "The monthly plan renews automatically every month until you cancel.",
    `You can pay by card or with Ixis. ${IXIS_PER_USD} Ixis = $1.`,
    `Cixy email drafts are ${JOB_IXIS.email} Ixis, offer letters are ${JOB_IXIS.offerLetter} Ixis, and property lookups are ${JOB_IXIS.propertyLookup} Ixis. Saving a contact is free. Inside a brokerage, those Cixy jobs are paid from the office Wallet.`,
    `Apixis keeps ${closedDealFeeLabel()} of a closed-deal fee. That share is recorded as pending and collected through Apixis Wallet.`,
  ].join(" ");
}
