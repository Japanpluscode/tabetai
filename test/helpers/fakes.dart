import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/auth_service.dart';
import 'package:tabetai/services/repositories.dart';
import 'package:tabetai/services/scan_service.dart';

class FakeAuth extends Fake implements AuthService {
  String? phone = '+819012345678';
  bool sent = false, reauthed = false, signedOut = false;
  String? failWith; // error code thrown by reauthenticate
  @override
  String? get currentPhone => phone;
  @override
  Future<void> sendCode(String p, {required void Function() onSent, required void Function(AppError) onError}) async {
    if (failWith == 'SEND') return onError(AppError('TOO_MANY'));
    sent = true;
    onSent();
  }

  @override
  Future<void> reauthenticate(String code) async {
    if (failWith == 'WRONG_CODE') throw AppError('WRONG_CODE');
    reauthed = true;
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

class FakeScan extends Fake implements ScanService {
  String? deletedWith;
  @override
  Future<void> deleteAccount(String smsCode) async => deletedWith = smsCode;
}

class FakeRepo extends Fake implements Repo {
  final updates = <Map<String, String?>>[];
  @override
  Future<void> updateProfile({String? name, String? email, String? avatar, String? lang, Map<String, dynamic>? notifPrefs}) async {
    updates.add({'name': name, 'email': email, 'avatar': avatar});
  }
}

AppUser testUser({String name = 'Hana', String email = 'h@x.com', String avatar = ''}) => AppUser(
      uid: 'u1', name: name, phone: '+819012345678', email: email, lang: 'en', role: 'customer',
      avatar: avatar, freeViews: 0, subStatus: 'none', subExpires: null, notifPrefs: const {},
    );
