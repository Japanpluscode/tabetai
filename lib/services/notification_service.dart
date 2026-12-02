import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Only in-app paths are accepted from a push payload (never a full URL).
String? safeLink(Object? link) =>
    link is String && link.startsWith('/') && !link.startsWith('//') ? link : null;

class NotificationService {
  static final _msg = FirebaseMessaging.instance;

  /// Ask permission AFTER the first successful visit (not at launch) and show an explanation first.
  static Future<bool> requestPermission() async {
    final s = await _msg.requestPermission(alert: true, badge: true, sound: true);
    return s.authorizationStatus == AuthorizationStatus.authorized ||
        s.authorizationStatus == AuthorizationStatus.provisional;
  }

  static Future<String> deviceId() async {
    final info = DeviceInfoPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) return (await info.androidInfo).id;
    return (await info.iosInfo).identifierForVendor ?? 'ios';
  }

  static Future<void> registerToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final token = await _msg.getToken();
    if (token == null) return;
    final id = await deviceId();
    await FirebaseFirestore.instance.collection('users').doc(uid).collection('devices').doc(id).set({
      'fcmToken': token,
      'platform': defaultTargetPlatform.name,
      'lastSeen': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    _msg.onTokenRefresh.listen((t) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('devices')
          .doc(id)
          .set({'fcmToken': t, 'lastSeen': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    });
  }

  static Future<void> removeToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final id = await deviceId();
    await FirebaseFirestore.instance.collection('users').doc(uid).collection('devices').doc(id).delete();
  }

  /// Push tap -> deep link. The payload `link` is an in-app path such as /receipt/abc.
  static Future<void> wireTaps(GoRouter router) async {
    final initial = await _msg.getInitialMessage();
    final first = safeLink(initial?.data['link']);
    if (first != null) router.go(first);
    FirebaseMessaging.onMessageOpenedApp.listen((m) {
      final link = safeLink(m.data['link']);
      if (link != null) router.go(link);
    });
  }
}
