/**
 * Seat rows written by the Stripe webhook.
 * Same table and fields as the Wallet path: renoxis_entitlements
 * (activated_at, seat_period_end, source, last_receipt_id).
 * Card payments never grant Ixis.
 */

export type SeatGrant = {
  userId: string;
  activatedAt: string | null;
  seatPeriodEnd: string | null;
  source: "wallet_capture" | "card";
  lastReceiptId: string | null;
  stripeCustomerId: string | null;
  stripeSubscriptionId: string | null;
};

export type StripeSeatStore = {
  /** True the first time this Stripe event id is seen. */
  claimEvent(eventId: string, eventType: string): Promise<boolean>;
  releaseEvent(eventId: string): Promise<void>;
  readSeat(userId: string): Promise<SeatGrant | null>;
  writeSeat(seat: SeatGrant): Promise<void>;
  findUserBySubscription(subscriptionId: string): Promise<string | null>;
};

export function laterIso(current: string | null, next: string | null) {
  if (!current) return next;
  if (!next) return current;
  const left = Date.parse(current);
  const right = Date.parse(next);
  if (!Number.isFinite(left)) return next;
  if (!Number.isFinite(right)) return current;
  return left >= right ? current : next;
}

/** End access now, without moving an already-lapsed period forward. */
export function revokeIso(current: string | null, at: Date) {
  const stamp = at.toISOString();
  if (!current) return stamp;
  const existing = Date.parse(current);
  if (!Number.isFinite(existing) || existing > at.getTime()) return stamp;
  return current;
}

/** Days a card seat survives a first failed payment (Awad's policy, 2026-12-09). */
export const SEAT_GRACE_DAYS = 7;

/**
 * Start the failed-payment grace window: a seat whose paid period has run
 * out gets its end moved to `at + SEAT_GRACE_DAYS`. A seat still inside its
 * paid period — or already inside a grace window — keeps its current end,
 * so repeated failure events (Stripe retries) never push the deadline out.
 * A seat with no paid period has nothing to grace and is returned unchanged.
 */
export function graceIso(current: string | null, at: Date) {
  if (!current) return current;
  const existing = Date.parse(current);
  if (!Number.isFinite(existing) || existing > at.getTime()) return current;
  const graceEnd = new Date(at.getTime() + SEAT_GRACE_DAYS * 24 * 60 * 60 * 1000);
  return laterIso(current, graceEnd.toISOString());
}
