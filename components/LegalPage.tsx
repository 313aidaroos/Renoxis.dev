import Link from "next/link";
import { FooterSocial } from "./FooterSocial";
import type { ReactNode } from "react";
import {
  LEGAL_COUNSEL,
  LEGAL_EMAIL,
  LEGAL_ENGLISH,
  LEGAL_LAW,
  LEGAL_OPERATOR,
  LEGAL_UPDATED,
} from "@/lib/renoxis/legal";
import "./command-desk.css";

export function LegalIntro() {
  return (
    <>
      <p>
        {LEGAL_OPERATOR} Questions go to{" "}
        <a href={`mailto:${LEGAL_EMAIL}`}>{LEGAL_EMAIL}</a>. {LEGAL_ENGLISH}
      </p>
      <p>{LEGAL_COUNSEL}</p>
    </>
  );
}

export function LegalLaw() {
  return <p>{LEGAL_LAW}</p>;
}

export function LegalPage({
  title,
  updated = LEGAL_UPDATED,
  children,
}: {
  title: string;
  updated?: string;
  children: ReactNode;
}) {
  return (
    <div className="renoxis legal-page">
      <a className="skip-link" href="#legal-content">
        Skip to content
      </a>
      <header className="legal-bar">
        <Link className="brand" href="/">
          <img className="brand-mark" src="/brand/mark.png" alt="" width={56} height={56} />
          <span>
            <strong>RENOXIS</strong>
            <small>People. Properties. A brighter tomorrow.</small>
          </span>
        </Link>
        <p>Apixis Dev LLC, Peoria, Illinois</p>
        <Link href="/">Back to workspace</Link>
      </header>
      <main id="legal-content">
        <article className="desk-panel legal-doc" lang="en" translate="no">
          <h1>{title}</h1>
          <p className="muted">Last updated {updated}</p>
          {children}
        </article>
      </main>
      <footer>
        <span>
          RENOXIS <b>·</b> Apixis Dev LLC, Peoria, Illinois
        </span>
        <div>
          <Link href="/privacy">Privacy</Link>
          <Link href="/terms">Terms</Link>
          <Link href="/refunds">Refunds</Link>
          <Link href="/">Home</Link>
          <FooterSocial />
        </div>
      </footer>
    </div>
  );
}
