import type { Metadata } from "next";
import Link from "next/link";
import { LegalIntro, LegalLaw, LegalPage } from "@/components/LegalPage";
import { LEGAL_EMAIL, LEGAL_RECEIPTS } from "@/lib/renoxis/legal";

export const metadata: Metadata = {
  title: "Privacy Policy — Renoxis",
  description:
    "How Renoxis, operated by Apixis Dev LLC, handles accounts, CRM records, documents, Cixy, and payments.",
};

export default function PrivacyPolicy() {
  return (
    <LegalPage title="Privacy Policy">
      <LegalIntro />
      <p>
        This policy describes Renoxis as it works today, including sign-in,
        workspace records, Cixy, optional Google Connect, card checkout, and
        Ixis payments. Prices, renewal, and refunds are on the{" "}
        <Link href="/terms">Terms of Service</Link> and{" "}
        <Link href="/refunds">Refunds &amp; cancellation</Link>.
      </p>

      <h2>Account</h2>
      <p>
        You can sign in with Apixis ID, a magic link sent to the email address
        you enter, or a password on a Renoxis account. Supabase stores the
        account and the session cookie that keeps you signed in. Keep access
        to that inbox, and do not paste passwords or API keys into the
        workspace or into chat.
      </p>

      <h2>CRM records and private documents</h2>
      <p>
        When you are signed in, you can save leads, clients, properties,
        transactions, tasks, appointments, renovation notes, social drafts,
        email drafts, document links, and workspace preferences. You can also
        upload private PDF, PNG, JPG, or text files up to 4 MB. Supabase stores
        those records and files for your account. Other customers are not meant
        to read them. Download links for uploaded files are short-lived.
      </p>
      <p>
        You can edit or delete individual records, delete uploaded files, and
        export the records the workspace returns as JSON. Signing out ends the
        session in that browser. There is no self-serve control that deletes
        the whole account. To ask for access, a correction, or account removal,
        email <a href={`mailto:${LEGAL_EMAIL}`}>{LEGAL_EMAIL}</a>.
      </p>
      <p>
        Cixy appearance choices save on this device. They are not a copy of
        your CRM.
      </p>

      <h2>Cixy and listing helpers</h2>
      <p>
        Chat with Cixy and listing-copy generation send each request to one of
        several AI providers. Ordinary requests try free providers first —
        Cloudflare AI, Google Gemini, OpenRouter, and Groq, in that order —
        and Anthropic answers when none of them can. If no provider is
        configured, or none can complete the request, those features stay
        unavailable and your saved records remain in Supabase.
      </p>
      <p>
        Some requests never go to the free providers. If your text mentions
        wallet, payment, bank, card, or trading-account details, it is sent to
        Anthropic only. When a request does run, the text you submit is sent
        to the provider that answers it. Chat also sends a limited snapshot of
        saved workspace fields so Cixy can refer to them. Renoxis does not
        keep a server archive of the chat. The conversation stays in that
        browser session. Cixy cannot read your inbox, fetch a listing page, or
        send messages from chat.
      </p>

      <h2>Google Connect</h2>
      <p>
        Connecting Google is optional, and only after the site owner finishes
        Google setup. If you connect your own account, Renoxis can read Gmail
        metadata and snippets and can read calendar events. Publishing a
        calendar event requires your review, does not invite attendees, and
        does not send mail. Connection tokens are encrypted on the server. You
        can disconnect Google from Connections. This is not a live “send mail”
        feature.
      </p>

      <h2>Payments, receipts, and billing history</h2>
      <p>{LEGAL_RECEIPTS}</p>
      <p>
        Seat and plan card checkout opens Stripe Checkout. Renoxis receives the
        checkout result, the amount, and a receipt reference. It does not
        receive card numbers. Buying Ixis leaves this site for Apixis Wallet
        at https://wallet.apixis.dev. That link does not send your CRM records.
        The <Link href="/refunds">Refunds &amp; cancellation</Link> page explains
        how to cancel and how to ask for a refund.
      </p>

      <h2>Drafts, and what is not connected</h2>
      <p>
        You may save an email draft or ask Cixy to draft an offer letter. Those
        stay as drafts in your workspace or in the chat session. Renoxis does
        not send them. Outbound email is not silently enabled. A real send, if
        one is added later, would have to wait for your explicit approval.
      </p>
      <p>
        Licensed MLS feeds, Outlook, external CRM sync, social publishing, and
        renovation image generation are not connected. A public listing link
        you save is only the link you typed. Commission figures are numbers you
        enter, not a cash balance.
      </p>

      <h2>Fair housing</h2>
      <p>
        Use Renoxis for factual, inclusive property descriptions. Do not use it
        to target, prefer, or exclude people in housing advertisements or
        outreach based on race, color, religion, sex, national origin,
        disability, familial status, or other characteristics protected by fair
        housing law.
      </p>

      <h2>Who else handles data</h2>
      <ul>
        <li>Supabase — accounts, sessions, CRM records, and private files.</li>
        <li>
          Anthropic — AI requests that mention wallet, payment, bank, card, or
          trading-account details, and any Cixy or listing-copy request the
          free providers cannot answer.
        </li>
        <li>
          Cloudflare AI, Google Gemini, OpenRouter, and Groq — ordinary Cixy
          and listing-copy requests, which try these free providers first.
        </li>
        <li>
          Google — Gmail and Calendar data, only if you choose to connect
          Google.
        </li>
        <li>
          Stripe — card checkout for the start fee and the monthly plan. Renoxis
          does not receive card numbers.
        </li>
        <li>
          Apixis Wallet — the Ixis balance, Ixis charges, and the Wallet
          receipt history for this account.
        </li>
      </ul>
      <p>
        Renoxis does not sell workspace data and does not share one customer’s
        records with another Apixis company for that company’s own marketing.
        There is no separate advertising tracker in the product. The Analytics
        view adds up records you saved.
      </p>

      <LegalLaw />

      <h2>Contact</h2>
      <p>
        For a privacy question, an access or correction request, or an
        account-removal request, email{" "}
        <a href={`mailto:${LEGAL_EMAIL}`}>{LEGAL_EMAIL}</a>. These pages stay
        available without signing in.
      </p>
    </LegalPage>
  );
}
