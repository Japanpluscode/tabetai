import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import '../l10n/app_localizations.dart';
import '../models/models.dart';

/// Maps a server error code (blueprint 3.7) to a localized message.
String errorText(BuildContext context, Object e) {
  final l = AppLocalizations.of(context)!;
  final code = e is AppError ? e.code : 'GENERIC';
  switch (code) {
    case 'WRONG_DAY':
      final days = e is AppError ? (e.data['days'] as List?)?.cast<int>() ?? const [] : const <int>[];
      final name = e is AppError ? (e.data['name'] ?? '') as String : '';
      return l.wrongDay(name, dayNames(l, days));
    case 'TOO_FAR':
      return l.errTooFar;
    case 'WEAK_GPS':
      return l.errWeakGps;
    case 'MOCK_LOCATION':
      return l.errMock;
    case 'CLOSED':
      return l.errClosed;
    case 'ALREADY_USED_TODAY':
      return l.errAlreadyUsed;
    case 'QR_EXPIRED':
      return l.errQrExpired;
    case 'QR_INVALID':
      return l.errQrInvalid;
    case 'BILL_DUPLICATE':
      return l.errBillDuplicate;
    case 'SUSPENDED':
      return l.errSuspended;
    case 'SUBSCRIPTION_REQUIRED':
      return l.errSubscription;
    case 'BELOW_MINIMUM':
      return l.errBelowMin;
    case 'CHANGE_TOO_SOON':
      return l.errChangeTooSoon(e is AppError ? (e.data['nextAllowed'] ?? '').toString() : '');
    case 'DAILY_LIMIT':
      return l.errDailyLimit;
    case 'RATE_LIMITED':
      return l.errRateLimited;
    case 'VISIT_OPEN':
      return l.errVisitOpen;
    case 'SELF_SCAN':
      return l.errSelfScan;
    case 'VISIT_EXPIRED':
      return l.errVisitExpired;
    case 'BILL_INVALID':
      return l.errBillInvalid;
    case 'BILL_UNREADABLE':
      return l.errBillUnreadable;
    case 'DAY_CLOSED':
      return l.errDayClosed;
    case 'NO_BILL_TOO_HIGH':
      return l.errNoBillTooHigh;
    case 'AMOUNT_INVALID':
      return l.errAmountInvalid;
    case 'COUPON_INVALID':
      return l.errCouponInvalid;
    case 'RATING_CLOSED':
      return l.errRatingClosed;
    case 'ALREADY_RATED':
      return l.errAlreadyRated;
    case 'REAUTH_REQUIRED':
      return l.errReauth;
    case 'STAFF_LIMIT':
      return l.errStaffLimit;
    case 'ALREADY_REPLIED':
      return l.errAlreadyReplied;
    case 'ALREADY_REGISTERED':
      return l.errAlreadyRegistered;
    case 'PHONE_REQUIRED':
      return l.errPhoneRequired;
    case 'PHONE_IN_USE':
      return l.errPhoneInUse;
    case 'WRONG_LOGIN':
      return l.errWrongLogin;
    case 'ACCOUNT_EXISTS_OTHER':
      return l.errAccountExistsOther;
    case 'EMAIL_IN_USE':
      return l.errEmailInUse;
    case 'INVALID_EMAIL':
      return l.errEmail;
    case 'WEAK_PASSWORD':
      return l.errWeakPassword;
    case 'DEVICE_NOT_TRUSTED':
      return l.errDeviceNotTrusted;
    case 'NETWORK':
      return l.errNetwork;
    case 'WRONG_CODE':
      return l.errWrongCode;
    case 'TOO_MANY':
      return l.errTooMany;
    default:
      return l.errGeneric;
  }
}

String dayNames(AppLocalizations l, List<int> days) {
  final names = <String>[];
  for (final d in days) {
    switch (d % 7) {
      case 0:
        names.add(l.days_0);
      case 1:
        names.add(l.days_1);
      case 2:
        names.add(l.days_2);
      case 3:
        names.add(l.days_3);
      case 4:
        names.add(l.days_4);
      case 5:
        names.add(l.days_5);
      default:
        names.add(l.days_6);
    }
  }
  return names.join(' / ');
}

/// For screens that load data: a real network problem says so; anything else shows its short code.
String loadErrorText(BuildContext context, Object e) {
  final l = AppLocalizations.of(context)!;
  if (e is AppError) return errorText(context, e);
  if (e is FirebaseException) {
    if (e.code == 'unavailable' || e.code == 'network-request-failed') return l.errNetwork;
    return l.errLoad(e.code);
  }
  return l.errLoad('error');
}
