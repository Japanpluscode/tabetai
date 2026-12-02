import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/constants.dart';
import '../models/models.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  String? _verificationId;
  int? _resendToken;

  Stream<User?> get changes => _auth.authStateChanges();
  User? get current => _auth.currentUser;
  String? get currentPhone => _auth.currentUser?.phoneNumber;

  /// Japan numbers: user types 090..., we convert to +8190...
  static String normalizeJp(String raw) {
    var s = raw.replaceAll(RegExp(r'[^0-9+]'), '');
    if (s.startsWith('+')) return s;
    if (s.startsWith('0')) s = s.substring(1);
    return '+81$s';
  }

  Future<void> sendCode(String phone, {required void Function() onSent, required void Function(AppError) onError}) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: normalizeJp(phone),
      forceResendingToken: _resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (cred) async => _auth.signInWithCredential(cred),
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
    await FirebaseFunctions.instanceFor(region: K.region)
        .httpsCallable('registerUser')
        .call({'name': name, 'email': email, 'lang': lang});
  }

  Future<void> signOut() => _auth.signOut();
}
