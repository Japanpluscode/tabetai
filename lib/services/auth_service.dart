import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';
import '../models/models.dart';
import 'device_id.dart';

/// Result of attaching a verified phone number to the current account.
enum LinkResult {
  /// The phone is now part of this account.
  linked,

  /// The number already had an account: we signed in to it instead (this one was empty).
  switched,
}

class AuthService {
  final _auth = FirebaseAuth.instance;
  String? _verificationId;
  int? _resendToken;

  Stream<User?> get changes => _auth.authStateChanges();
  User? get current => _auth.currentUser;
  String? get currentPhone => _auth.currentUser?.phoneNumber;
  bool get isSignedIn => _auth.currentUser != null;
  String? get currentName => _auth.currentUser?.displayName;
  String? get currentEmail => _auth.currentUser?.email;
  /// true only when the account signs in with email and password (not Google, Apple or phone only).
  bool get usesPassword => _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;

  /// Japan numbers: user types 090..., we convert to +8190...
  static String normalizeJp(String raw) {
    var s = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (s.startsWith('+')) return s;
    if (s.startsWith('0')) s = s.substring(1);
    return '+81$s';
  }

  /// With [link], the code is attached to the signed-in account instead of signing in.
  /// [onAuto] is called when Android verifies the SMS by itself (no code typing).
  Future<void> sendCode(String phone, {required void Function() onSent, required void Function(AppError) onError, bool link = false, void Function(LinkResult)? onAuto}) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: normalizeJp(phone),
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async {
        if (!link) {
          await _auth.signInWithCredential(cred);
          onAuto?.call(LinkResult.linked);
          return;
        }
        try {
          onAuto?.call(await _linkCredential(cred));
        } on AppError catch (e) {
          onError(e);
        }
      },
      verificationFailed: (e) {
        onError(AppError(e.code == 'too-many-requests' ? 'TOO_MANY' : (e.code == 'network-request-failed' ? 'NETWORK' : 'GENERIC')));
      },
      codeSent: (id, token) {
        _verificationId = id;
        _resendToken = token;
        onSent();
      },
      codeAutoRetrievalTimeout: (id) => _verificationId = id,
    );
  }

  /// Returns true if this phone already has a profile.
  Future<bool> verify(String code) async {
    final id = _verificationId;
    if (id == null) throw AppError('GENERIC');
    try {
      final cred = PhoneAuthProvider.credential(verificationId: id, smsCode: code);
      await _auth.signInWithCredential(cred);
    } on FirebaseAuthException catch (e) {
      throw AppError(e.code == 'invalid-verification-code' ? 'WRONG_CODE' : 'GENERIC');
    }
    final r = await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('hasProfile').call<Map<dynamic, dynamic>>();
    return r.data['exists'] == true;
  }

  /// Attaches the phone to the current (anonymous) account. If the number already has an account,
  /// signs in to that one instead and reports [LinkResult.switched].
  Future<LinkResult> linkPhone(String code) async {
    final id = _verificationId;
    if (id == null) throw AppError('GENERIC');
    return _linkCredential(PhoneAuthProvider.credential(verificationId: id, smsCode: code));
  }

  Future<LinkResult> _linkCredential(AuthCredential cred) async {
    final user = _auth.currentUser;
    if (user == null) throw AppError('GENERIC');
    try {
      await user.linkWithCredential(cred);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'credential-already-in-use' || e.code == 'account-exists-with-different-credential') {
        await _auth.signInWithCredential(e.credential ?? cred);
        await confirmDevice().catchError((_) {}); // they just proved the number: this phone is trusted
        return LinkResult.switched;
      }
      if (e.code == 'invalid-verification-code') throw AppError('WRONG_CODE');
      if (e.code == 'too-many-requests') throw AppError('TOO_MANY');
      throw AppError('GENERIC');
    }
    await user.getIdToken(true); // the new token carries the phone number
    try {
      await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('completePhone').call({'deviceId': await DeviceIdService.get()});
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      throw AppError(d is Map && d['code'] is String ? d['code'] as String : 'GENERIC');
    }
    return LinkResult.linked;
  }

  AppError _authError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-email':
        return AppError('WRONG_LOGIN');
      case 'too-many-requests':
        return AppError('TOO_MANY');
      case 'network-request-failed':
        return AppError('NETWORK');
      case 'account-exists-with-different-credential':
        return AppError('ACCOUNT_EXISTS_OTHER');
      case 'email-already-in-use':
        return AppError('EMAIL_IN_USE');
      case 'weak-password':
        return AppError('WEAK_PASSWORD');
      case 'canceled':
      case 'cancelled':
      case 'web-context-canceled':
      case 'popup-closed-by-user':
      case 'user-cancelled':
        return AppError('CANCELLED'); // the user closed the window: not an error to show
      default:
        return AppError('GENERIC');
    }
  }

  Future<void> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw _authError(e);
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await _auth.signInWithProvider(GoogleAuthProvider()..addScope('email'));
    } on FirebaseAuthException catch (e) {
      throw _authError(e);
    }
  }

  Future<void> signInWithApple() async {
    try {
      await _auth.signInWithProvider(AppleAuthProvider()..addScope('email')..addScope('name'));
    } on FirebaseAuthException catch (e) {
      throw _authError(e);
    }
  }

  /// Always looks successful to the caller, so it cannot be used to find out which emails have accounts.
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') throw AppError('NETWORK');
    }
  }

  /// Trusts this phone. Works only right after a phone sign-in / SMS re-check (the server verifies the token).
  Future<void> confirmDevice() async {
    try {
      await _auth.currentUser?.getIdToken(true);
      await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('confirmDevice').call({'deviceId': await DeviceIdService.get()});
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      throw AppError(d is Map && d['code'] is String ? d['code'] as String : 'GENERIC');
    }
  }

  /// The user typed the SMS code sent to the account's own number: re-sign in with it, then trust this phone.
  Future<void> confirmDeviceWithCode(String code) async {
    final id = _verificationId;
    final user = _auth.currentUser;
    if (id == null || user == null) throw AppError('GENERIC');
    try {
      await user.reauthenticateWithCredential(PhoneAuthProvider.credential(verificationId: id, smsCode: code));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') throw AppError('WRONG_CODE');
      if (e.code == 'too-many-requests') throw AppError('TOO_MANY');
      throw AppError('GENERIC');
    }
    await confirmDevice();
  }

  /// Sign-up without a phone. Not signed in yet: creates an email + password account.
  /// Already signed in (Google, Apple or SMS): only the profile is created and the password is ignored.
  /// The phone comes after payment.
  Future<void> signUp(String name, String email, String password, String lang) async {
    final created = _auth.currentUser == null;
    if (created) {
      try {
        await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      } on FirebaseAuthException catch (e) {
        throw e.code == 'invalid-email' ? AppError('INVALID_EMAIL') : _authError(e);
      }
    }
    try {
      await register(name, email, lang);
    } catch (_) {
      // Do not leave an account without a profile behind.
      if (created) await _auth.currentUser?.delete().catchError((_) {});
      rethrow;
    }
  }

  /// Re-checks the signed-in user with a fresh SMS code (needed before account deletion).
  Future<void> reauthenticate(String code) async {
    final id = _verificationId;
    final user = _auth.currentUser;
    if (id == null || user == null) throw AppError('GENERIC');
    try {
      await user.reauthenticateWithCredential(PhoneAuthProvider.credential(verificationId: id, smsCode: code));
    } on FirebaseAuthException catch (e) {
      throw AppError(e.code == 'invalid-verification-code' ? 'WRONG_CODE' : 'GENERIC');
    }
  }

  Future<void> register(String name, String email, String lang) async {
    try {
      await FirebaseFunctions.instanceFor(region: K.region).httpsCallable('registerUser').call({'name': name, 'email': email, 'lang': lang});
    } on FirebaseFunctionsException catch (e) {
      final d = e.details;
      throw AppError(d is Map && d['code'] is String ? d['code'] as String : 'GENERIC');
    }
  }

  Future<void> signOut() => _auth.signOut();
}
