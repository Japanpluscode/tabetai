import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'notification_service.dart';

/// Android notification channels (blueprint 8.1).
const pushChannels = {'visits': 'Visits', 'coupons': 'Coupons', 'reminders': 'Reminders', 'account': 'Account'};

/// Channel for a push payload; unknown or missing -> account.
String channelFor(Map<String, dynamic> data) {
  final c = data['channel'];
  return c is String && pushChannels.containsKey(c) ? c : 'account';
}

/// Shows pushes that arrive while the app is open (Android) and routes taps to their deep link.
class PushService {
  static final _local = FlutterLocalNotificationsPlugin();

  static Future<void> init(GoRouter router) async {
    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_notification'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
      onDidReceiveNotificationResponse: (r) {
        final link = safeLink(r.payload);
        if (link != null) router.go(link);
      },
    );
    final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    for (final e in pushChannels.entries) {
      await android?.createNotificationChannel(AndroidNotificationChannel(e.key, e.value, importance: Importance.high));
    }
    // iOS shows foreground pushes itself.
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    FirebaseMessaging.onMessage.listen((m) {
      if (defaultTargetPlatform != TargetPlatform.android) return;
      final n = m.notification;
      if (n == null) return;
      final channel = channelFor(m.data);
      _local.show(
        m.hashCode,
        n.title,
        n.body,
        NotificationDetails(android: AndroidNotificationDetails(channel, pushChannels[channel]!, importance: Importance.high, priority: Priority.high)),
        payload: safeLink(m.data['link']),
      );
    });
    await NotificationService.wireTaps(router);
  }
}
