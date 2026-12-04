import { HttpsError } from 'firebase-functions/v2/https';

/**
 * Stable error codes (blueprint 3.7). The app maps each code to a localized message.
 * The code travels in details.code (and in message as a fallback).
 */
export type ErrorCode =
  | 'WRONG_DAY' | 'TOO_FAR' | 'WEAK_GPS' | 'MOCK_LOCATION' | 'CLOSED' | 'ALREADY_USED_TODAY'
  | 'QR_EXPIRED' | 'QR_INVALID' | 'BILL_DUPLICATE' | 'SUSPENDED' | 'SUBSCRIPTION_REQUIRED'
  | 'BELOW_MINIMUM' | 'DAILY_LIMIT' | 'RATE_LIMITED' | 'VISIT_OPEN' | 'SELF_SCAN' | 'VISIT_EXPIRED'
  | 'BILL_INVALID' | 'BILL_UNREADABLE' | 'AMOUNT_INVALID' | 'NO_BILL_TOO_HIGH' | 'DAY_CLOSED' | 'COUPON_INVALID' | 'CHANGE_TOO_SOON'
  | 'DEVICE_NOT_TRUSTED' | 'PHONE_REQUIRED' | 'PHONE_IN_USE' | 'STAFF_LIMIT' | 'ALREADY_REPLIED' | 'RATING_CLOSED' | 'ALREADY_RATED' | 'REAUTH_REQUIRED' | 'NOT_CONFIGURED' | 'ALREADY_REGISTERED' | 'NOT_REGISTERED' | 'NOT_FOUND' | 'FORBIDDEN' | 'INVALID_ARGUMENT' | 'GENERIC';

export class AppError extends HttpsError {
  readonly appCode: ErrorCode;
  constructor(code: ErrorCode, data: Record<string, unknown> = {}) {
    super('failed-precondition', code, { code, ...data });
    this.appCode = code;
  }
}
