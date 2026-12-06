import { createHash } from 'node:crypto';
import { HttpsError } from 'firebase-functions/v2/https';
import { AppError } from './errors';
import type { StoreVerifier, SubStatus, VerifiedPurchase } from '../handlers/billing';

export const PLAY_PACKAGE = 'com.tabetaiapp.app';

/** Google Play subscription state (Play Developer API, subscriptionsv2) -> our status. */
export function mapPlayState(state: string | undefined): SubStatus {
  switch (state) {
    case 'SUBSCRIPTION_STATE_ACTIVE': return 'active';
    case 'SUBSCRIPTION_STATE_IN_GRACE_PERIOD': return 'grace';
    // Cancelled by the user but paid until the end of the period: access continues until expiry.
    case 'SUBSCRIPTION_STATE_CANCELED': return 'cancelled_active_until_period_end';
    default: return 'expired'; // PENDING, ON_HOLD, PAUSED, EXPIRED, unknown
  }
}

interface PlayLineItem { productId?: string; expiryTime?: string }
interface PlaySubscription { subscriptionState?: string; lineItems?: PlayLineItem[] }

/** Strict reading of the Google answer. Anything odd becomes null. */
export function parsePlaySubscription(j: unknown, token: string, productId: string): VerifiedPurchase | null {
  if (typeof j !== 'object' || j === null) return null;
  const o = j as PlaySubscription;
  const item = (o.lineItems ?? []).find((l) => l.productId === productId);
  if (!item || typeof item.expiryTime !== 'string') return null;
  const expiresAt = new Date(item.expiryTime);
  if (Number.isNaN(expiresAt.getTime())) return null;
  return {
    status: mapPlayState(o.subscriptionState),
    plan: productId.includes('yearly') ? 'yearly' : 'monthly',
    expiresAt,
    originalTransactionId: 'gp_' + createHash('sha256').update(token).digest('hex').slice(0, 32),
  };
}

/** Asks Google Play whether a purchase token is a live subscription. The server's own Google identity must be allowed in Play Console > API access. */
export class GooglePlayVerifier implements StoreVerifier {
  constructor(
    private readonly accessToken: () => Promise<string>,
    private readonly fetchFn: typeof fetch = fetch,
    private readonly pkg: string = PLAY_PACKAGE,
  ) {}

  async verify(i: { store: string; productId: string; receipt: string }): Promise<VerifiedPurchase> {
    let res: Response;
    try {
      res = await this.fetchFn(`https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${this.pkg}/purchases/subscriptionsv2/tokens/${encodeURIComponent(i.receipt)}`, {
        headers: { authorization: `Bearer ${await this.accessToken()}` },
      });
    } catch {
      throw new AppError('GENERIC');
    }
    if (res.status === 404 || res.status === 410 || res.status === 400) throw new AppError('INVALID_ARGUMENT');
    if (res.status === 401 || res.status === 403) throw new HttpsError('failed-precondition', 'NOT_CONFIGURED', { code: 'NOT_CONFIGURED' });
    if (!res.ok) throw new AppError('GENERIC');
    const p = parsePlaySubscription(await res.json(), i.receipt, i.productId);
    if (!p) throw new AppError('INVALID_ARGUMENT');
    return p;
  }
}

/** Sends each store to its verifier. Apple is not set up yet, so it is refused. */
export function storeRouter(google: StoreVerifier, apple: StoreVerifier): StoreVerifier {
  return {
    verify: (i) => (i.store === 'google_play' ? google : apple).verify(i),
  };
}
