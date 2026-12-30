import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../models/app_notification.dart';

abstract class NotificationService {
  bool get isFirebaseMessagingReady;
  String? get fcmToken;
  Stream<AppNotification> get onMessage;

  Future<void> initialize();
  Future<void> dispose();
}

/// Firebase Cloud Messaging wrapper that listens for real-time foreground
/// notifications on the `mendora_repairs` topic and safely degrades when
/// `google-services.json` is not yet configured.
class FirebaseNotificationService implements NotificationService {
  FirebaseNotificationService();

  final StreamController<AppNotification> _messageController =
      StreamController<AppNotification>.broadcast();

  StreamSubscription<RemoteMessage>? _fcmSub;
  StreamSubscription<String>? _registrationSub;
  bool _ready = false;
  String? _token;

  @override
  bool get isFirebaseMessagingReady => _ready;

  @override
  String? get fcmToken => _token;

  @override
  Stream<AppNotification> get onMessage => _messageController.stream;

  @override
  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) {
      _ready = false;
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _registrationSub = messaging.onRegistered.listen((token) {
        _token = token;
      });
      await messaging.register();
      await messaging.subscribeToTopic('mendora_repairs');

      _fcmSub = FirebaseMessaging.onMessage.listen((remote) {
        final notification = AppNotification(
          id: remote.messageId ??
              'fcm-${DateTime.now().millisecondsSinceEpoch}',
          title: remote.notification?.title ?? 'Mendora Update',
          body: remote.notification?.body ??
              remote.data['body']?.toString() ??
              'Open Mendora to view this update.',
          type: _parseType(remote.data['type']?.toString()),
          timestamp: DateTime.now(),
          targetGuideId: remote.data['guideId']?.toString(),
          fromFirebase: true,
        );
        if (!_messageController.isClosed) {
          _messageController.add(notification);
        }
      });

      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  NotificationType _parseType(String? raw) {
    return switch (raw) {
      'shopUpdate' => NotificationType.shopUpdate,
      'community' => NotificationType.community,
      'milestone' => NotificationType.milestone,
      'reminder' => NotificationType.reminder,
      _ => NotificationType.repairTip,
    };
  }

  @override
  Future<void> dispose() async {
    await _fcmSub?.cancel();
    await _registrationSub?.cancel();
    await _messageController.close();
  }
}
