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
  title: "Terms of Service — Renoxis",
  description:
    "Terms for the Renoxis real-estate workspace, Cixy, and paid plans, operated by Apixis Dev LLC.",
};

export default async function TermsOfService() {
  await connection();
  return (
    <LegalPage title="Terms of Service">
      <LegalIntro />
      <p>
        These terms cover use of Renoxis, a real-estate workspace from Apixis
        Dev LLC. By signing in, paying, or saving data, you agree to them. You
        can read them without an account. The{" "}
        <Link href="/privacy">Privacy Policy</Link> explains what is stored.
        The <Link href="/refunds">Refunds &amp; cancellation</Link> page is part
        of these terms.
      </p>

      <h2>Who may use Renoxis</h2>
      <p>
        You must be old enough to form a binding contract where you live. You
        are responsible for having the right to store the information you put
        in the workspace.
      </p>

      <h2>The service</h2>
      <p>
        Renoxis is a workspace for real-estate agents, developers, and
        brokerages. Features can change, pause, or be removed. A status that
        says a provider is “configured” means the deployment has the setting;
        it does not promise that a paid AI call, a Google consent step, or any
        other provider step has succeeded. The service is offered as available,
        without a service-level commitment.
      </p>

      <h2>Your account and your records</h2>
      <p>
        You sign in with Apixis ID, an email link, or a password on an email
        you control. You are responsible for that inbox and for anyone who uses
        a browser where you are signed in. Records, files, and drafts you enter
        are yours to maintain. You are responsible for their accuracy and for
        having the right to store them in a CRM. Do not enter passwords or API
        keys.
      </p>
      <p>
        You can edit and delete records, delete uploaded files, and export
        records as JSON. Export covers the records the workspace returns, which
        can be capped. There is no in-product button that deletes the entire
        account. To ask for account removal, email{" "}
        <a href={`mailto:${LEGAL_EMAIL}`}>{LEGAL_EMAIL}</a>. Keep your own
        copies of anything you cannot afford to lose.
      </p>

      <h2>Acceptable use and fair housing</h2>
      <p>
        Use Renoxis for lawful real-estate work. Do not use it to harass,
        stalk, or build sensitive profiles of people, to reach into another
        customer’s workspace, or to pull secrets out of the assistant.
      </p>
      <p>
        Advertise with factual, inclusive copy. Do not use Renoxis to target or
        exclude people in housing ads or outreach based on race, color,
        religion, sex, national origin, disability, familial status, or other
        protected characteristics. You are responsible for what you publish
        outside Renoxis.
      </p>

      <h2>Cixy, drafts, and sending</h2>
      <p>
        Cixy and the listing helper are drafting aids. They can be wrong. They
        are not a broker, lawyer, lender, appraiser, inspector, or fair-housing
        authority. Check facts, license rules, and current law before you rely
        on a draft. Offer letters, emails, listing copy, and social posts
        created here are drafts for you to review.
      </p>
      <p>
        Renoxis does not send email, offer letters, or social posts for you.
        Sending is not silently enabled. A send feature, if one is added later,
        would require your explicit approval before anything left your account.
      </p>

      <h2>Connections</h2>
      <p>
        Google Connect is optional. It is read-oriented for mail: inbox
        snippets and calendar events you authorize. Creating a calendar event
        still requires your review and does not invite attendees or send mail.
        Outlook, MLS feeds, and external CRM sync are not part of the service
        today.
      </p>

      <h2>Fees and payment</h2>
      <p>{legalPriceParagraph()}</p>
      <p>
        Card checkout opens Stripe Checkout on the shared Apixis account. Ixis
        payments open Apixis Wallet. If card checkout is not configured on a
        deployment, the card button stays off and nothing is charged. Paid
        Ixis are a closed-loop platform credit. They are not cash, a currency,
        or an investment, and they cannot be withdrawn.
      </p>
      <p>{LEGAL_RECEIPTS}</p>

      <h2>Cancellation and refunds</h2>
      <p>
        {LEGAL_CANCEL} {LEGAL_PARTIAL} {LEGAL_ACTIVATION}
      </p>
      <p>
        {LEGAL_HOW_TO_REQUEST} The full policy is on{" "}
        <Link href="/refunds">Refunds &amp; cancellation</Link>.
      </p>

      <h2>No professional advice</h2>
      <p>
        Nothing in Renoxis is legal, tax, lending, appraisal, or brokerage
        advice. Commission totals are estimates from numbers you enter, not
        money held for you. To the extent the law allows, Apixis Dev LLC is not
        liable for lost deals, incorrect drafts, or decisions you make from the
        workspace. Nothing in these terms limits liability that the law does
        not allow us to limit.
      </p>

      <LegalLaw />

      <h2>Changes</h2>
      <p>
        We may update these terms. The date at the top of this page will
        change. Continuing to use Renoxis after an update means you accept the
        updated terms. The text on this page is the version in force.
      </p>
    </LegalPage>
  );
}
