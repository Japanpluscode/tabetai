import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabetai/models/models.dart';
import 'package:tabetai/services/auth_service.dart';
import 'dart:io';
import 'package:tabetai/services/owner_service.dart';
import 'package:tabetai/services/paywall_service.dart';
import 'package:tabetai/services/photo_picker.dart';
import 'package:tabetai/services/repositories.dart';
import 'package:tabetai/services/scan_service.dart';

class FakeAuth extends Fake implements AuthService {
  String? phone = '+819012345678';
  bool sent = false, reauthed = false, signedOut = false;
  String? failWith; // 'WRONG_CODE' for reauth/link, 'SEND' for sendCode
  // sign-up and phone linking
  final signUps = <List<String>>[];
  LinkResult linkResult = LinkResult.linked;
  String? linkError;
  bool lastSendWasLink = false;
  String? lastPhone;
  bool profileExistsOnVerify = true;
  @override
  Future<bool> verify(String code) async => profileExistsOnVerify;
  void Function(LinkResult)? autoCallback;
  // email / Google / Apple
  String? name, email;
  bool signedIn = false;
  @override
  bool get isSignedIn => signedIn;
  final emailLogins = <List<String>>[];
  int googleCalls = 0, appleCalls = 0;
  final resets = <String>[];
  String? socialError; // code thrown by email / Google / Apple sign-in
  @override
  String? get currentName => name;
  @override
  String? get currentEmail => email;
  @override
  Future<void> signInWithEmail(String e, String p) async {
    if (socialError != null) throw AppError(socialError!);
    emailLogins.add([e, p]);
  }

  @override
  Future<void> signInWithGoogle() async {
    if (socialError != null) throw AppError(socialError!);
    googleCalls++;
  }

  @override
  Future<void> signInWithApple() async {
    if (socialError != null) throw AppError(socialError!);
    appleCalls++;
  }

  @override
  Future<void> sendPasswordReset(String e) async => resets.add(e);
  @override
  String? get currentPhone => phone;
  @override
  Future<void> sendCode(String p, {required void Function() onSent, required void Function(AppError) onError, bool link = false, void Function(LinkResult)? onAuto}) async {
    lastSendWasLink = link;
    lastPhone = p;
    autoCallback = onAuto;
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
  Future<LinkResult> linkPhone(String code) async {
    if (linkError != null) throw AppError(linkError!);
    return linkResult;
  }

  @override
  Future<void> signUp(String name, String email, String password, String lang) async {
    if (failWith == 'SIGNUP') throw AppError('NETWORK');
    if (failWith == 'EMAIL_IN_USE') throw AppError('EMAIL_IN_USE');
    if (failWith == 'ALREADY_REGISTERED') throw AppError('ALREADY_REGISTERED');
    signUps.add([name, email, password, lang]);
  }

  int deviceConfirms = 0;
  final deviceCodes = <String>[];
  String? deviceError;
  @override
  Future<void> confirmDevice() async {
    if (deviceError != null) throw AppError(deviceError!);
    deviceConfirms++;
  }

  @override
  Future<void> confirmDeviceWithCode(String code) async {
    if (deviceError != null) throw AppError(deviceError!);
    deviceCodes.add(code);
    deviceConfirms++;
  }

  @override
  Future<void> signOut() async => signedOut = true;
}

class FakeScan extends Fake implements ScanService {
  String? deletedWith;
  final reports = <String>[];
  @override
  Future<void> deleteAccount(String smsCode) async => deletedWith = smsCode;
  @override
  Future<String> submitReport(String? visitId, String category, String text) async {
    reports.add('$visitId:$category:$text');
    return 'R000001';
  }
}

class FakeRepo extends Fake implements Repo {
  final updates = <Map<String, String?>>[];
  final prefsSaved = <Map<String, dynamic>>[];
  @override
  Future<void> updateProfile({String? name, String? email, String? avatar, String? lang, Map<String, dynamic>? notifPrefs}) async {
    if (notifPrefs != null) prefsSaved.add(notifPrefs);
    updates.add({'name': name, 'email': email, 'avatar': avatar});
  }
}

AppUser testUser({String name = 'Hana', String email = 'h@x.com', String avatar = '', List<String> trusted = const []}) => AppUser(
      uid: 'u1', name: name, phone: '+819012345678', email: email, lang: 'en', role: 'customer',
      avatar: avatar, freeViews: 0, subStatus: 'none', subExpires: null, notifPrefs: const {}, trustedDeviceIds: trusted,
    );

class FakeOwner extends Fake implements OwnerService {
  final calls = <String>[];
  Object? failWith; // thrown by edit/cancel/schedule

  @override
  Future<void> editVisitAmount(String visitId, int newAmount, String reason) async {
    if (failWith != null) throw failWith!;
    calls.add('edit:$visitId:$newAmount:$reason');
  }

  @override
  Future<Uint8List?> billPhoto(String visitId) async => null;

  @override
  Future<void> confirmVisit(String visitId) async {
    if (failWith != null) throw failWith!;
    calls.add('confirm:$visitId');
  }

  @override
  Future<void> cancelVisit(String visitId, String reason) async {
    if (failWith != null) throw failWith!;
    calls.add('cancel:$visitId:$reason');
  }

  @override
  Future<String> scheduleDiscountChange(String rid, Map<int, int> dayPercents, int minPurchase) async {
    if (failWith != null) throw failWith!;
    final days = dayPercents.keys.toList()..sort();
    calls.add('schedule:$rid:${days.map((d) => dayPercents[d]).toSet().length == 1 ? dayPercents[days.first] : days.map((d) => '$d=${dayPercents[d]}').join('+')}:${days.join(',')}:$minPurchase');
    return '2027-01-01';
  }

  @override
  Future<void> cancelDiscountChange(String rid) async {
    if (failWith != null) throw failWith!;
    calls.add('cancelChange:$rid');
  }

  int qrVersion = 1;
  int qrLoads = 0;
  bool qrFails = false;

  @override
  Future<QrInfo> getQr(String rid) async {
    qrLoads++;
    if (qrFails) throw AppError('NETWORK');
    return QrInfo('tabetai://r/$rid?t=v$qrVersion', qrVersion);
  }

  @override
  Future<QrInfo> regenerateQr(String rid) async {
    if (failWith != null) throw failWith!;
    qrVersion++;
    calls.add('regenerate');
    return QrInfo('tabetai://r/$rid?t=v$qrVersion', qrVersion);
  }

  @override
  Future<void> addDish(String rid, String name, int price, int order, {String description = '', String category = 'main', String photo = ''}) async => calls.add('add:$name:$price:$order:$category:$photo');

  @override
  Future<void> deleteDish(String rid, String id) async => calls.add('deleteDish:$id');

  @override
  Future<void> updateDish(String rid, String id, {String? name, int? price, bool? hidden, String? description, String? category, String? photo}) async =>
      calls.add('update:$id:$name:$price:$category');

  Map<String, dynamic>? registered;
  bool failNextUpload = false;
  int uploads = 0;
  final updates = <Map<String, dynamic>>[];
  String inviteResult = 'invited';

  @override
  Future<String> registerRestaurant(Map<String, dynamic> data) async {
    if (failWith != null) throw failWith!;
    registered = data;
    calls.add('register');
    return 'newrid';
  }

  @override
  Future<String> uploadPhoto(String rid, File f) async {
    if (failNextUpload) {
      failNextUpload = false;
      throw AppError('NETWORK');
    }
    return 'https://x/photo${++uploads}.jpg';
  }

  @override
  Future<String> uploadLicense(String rid, File f) async => 'restaurant-private/$rid/license.jpg';

  @override
  Future<void> updateRestaurant(String rid, Map<String, dynamic> fields) async {
    updates.add({'rid': rid, ...fields});
    calls.add('updateRestaurant');
  }

  @override
  Future<void> setPaused(String rid, bool paused) async => calls.add('paused:$paused');

  @override
  Future<String> inviteStaff(String rid, String email, String role) async {
    if (failWith != null) throw failWith!;
    calls.add('invite:$email:$role');
    return inviteResult;
  }

  @override
  Future<void> removeStaff(String rid, String staffUid) async => calls.add('removeStaff:$staffUid');

  @override
  Future<void> replyToReview(String visitId, String text) async {
    if (failWith != null) throw failWith!;
    calls.add('reply:$visitId:$text');
  }

  @override
  Future<void> reportReview(String visitId, String reason) async => calls.add('reportReview:$visitId:$reason');

  @override
  Future<void> reorderDishes(String rid, List<String> idsInOrder) async => calls.add('reorder:${idsInOrder.join(',')}');
}

Restaurant testRestaurant({String plan = 'free', int percent = 20, int minPurchase = 1000, List<int> days = const [1, 4], Map<String, dynamic>? pending}) =>
    Restaurant(
      id: 'r1', nameJa: '店', nameEn: 'Shop', category: 'sushi', address: 'Tokyo', photo: '', status: 'approved',
      lat: 35, lng: 139, radiusM: 100, ratingAvg: 4, percent: percent, ratingCount: 3, minPurchase: minPurchase,
      discountDays: days, hours: const {}, plan: plan, pendingChange: pending,
    );


class FakePicker extends Fake implements PhotoPicker {
  int picks = 0;
  @override
  Future<File?> pick({bool camera = false}) async => File('/tmp/fake_${picks++}.jpg');
}


class FakePaywall extends Fake implements PaywallService {
  int restores = 0;
  @override
  Future<void> restore() async => restores++;
}
