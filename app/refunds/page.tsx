import type { Metadata } from "next";
import Link from "next/link";
import { connection } from "next/server";
import { LegalIntro, LegalLaw, LegalPage } from "@/components/LegalPage";
import {
  LEGAL_ACTIVATION,
  LEGAL_CANCEL,
  LEGAL_EMAIL,
  LEGAL_HOW_TO_REQUEST,
  LEGAL_PARTIAL,
  LEGAL_RECEIPTS,
  legalPriceParagraph,
} from "@/lib/renoxis/legal";

export const metadata: Metadata = {
  title: "Refunds & cancellation — Renoxis",
  description:
    "How to cancel Renoxis and how refunds work for card and Ixis charges. Operated by Apixis Dev LLC, Peoria, Illinois.",
};

export default async function RefundsPage() {
  await connection();
  return (
    <LegalPage title="Refunds & cancellation">
      <LegalIntro />
      <p>
        This page is part of the <Link href="/terms">Terms of Service</Link>.
        It covers the Renoxis start fee, the monthly plan, and Cixy charges
        paid by card or with Ixis. You can read it without an account.
      </p>

      <h2>What you pay</h2>
      <p>{legalPriceParagraph()}</p>
      <p>
        The same amounts are on the <Link href="/pricing">Pricing</Link> page.
        Card checkout uses Stripe Checkout. Ixis checkout uses Apixis Wallet.
        You choose card or Ixis.
      </p>

      <h2>Cancellation</h2>
      <p>
        {LEGAL_CANCEL} Email {LEGAL_EMAIL} from the address on the account, and
        say that you want the renewal stopped. There is no separate cancel
        button in workspace settings. We stop the next renewal. The period you
        already paid for stays open until it ends.
      </p>

      <h2>Refunds</h2>
      <p>{LEGAL_PARTIAL}</p>
      <p>{LEGAL_ACTIVATION}</p>
      <p>
        A monthly fee is for that period of access. Cancelling does not by
        itself refund the month already underway. If the law where you live
        requires a refund, including a partial-month refund, that requirement
        controls.
      </p>

      <h2>How to request a refund or dispute a charge</h2>
      <p>{LEGAL_HOW_TO_REQUEST}</p>

      <h2>Receipts and billing history</h2>
      <p>{LEGAL_RECEIPTS}</p>
      <p>
        Use that receipt when you write to{" "}
        <a href={`mailto:${LEGAL_EMAIL}`}>{LEGAL_EMAIL}</a>. The{" "}
        <Link href="/privacy">Privacy Policy</Link> describes the payment data
        we store.
      </p>

      <LegalLaw />
    </LegalPage>
  );
}
