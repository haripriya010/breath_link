// lib/services/notification_service.dart
// Handles all local notifications for the BreathLink app.

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  // Singleton
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ---------------------------------------------------------------------------
  // Notification channel constants
  // ---------------------------------------------------------------------------
  static const String _channelId = 'breathlink_alerts';
  static const String _channelName = 'BreathLink Alerts';
  static const String _channelDesc =
      'Alerts for inhaler disconnection and distance warnings';

  // ---------------------------------------------------------------------------
  // INIT — call once in main()
  // ---------------------------------------------------------------------------
  Future<void> init() async {
    if (_initialized) return;

    // Android init settings
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS init settings (for future iOS support)
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request Android 13+ notification permission
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
    debugPrint('[NotificationService] Initialized successfully.');
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Could navigate to a specific screen here if needed
    debugPrint('[NotificationService] Notification tapped: ${response.id}');
  }

  // ---------------------------------------------------------------------------
  // INTERNAL HELPER
  // ---------------------------------------------------------------------------
  Future<void> _show({
    required int id,
    required String title,
    required String body,
    Importance importance = Importance.high,
    Priority priority = Priority.high,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: importance,
      priority: priority,
      playSound: true,
      enableVibration: true,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(id, title, body, details);
  }

  // ---------------------------------------------------------------------------
  // PUBLIC API
  // ---------------------------------------------------------------------------

  /// Fired when BLE device disconnects (device walked away / forgotten inhaler)
  Future<void> showDisconnectAlert() async {
    await _show(
      id: 1001,
      title: 'BreathLink Alert ⚠️',
      body: 'You forgot your inhaler! Please keep it nearby.',
      importance: Importance.max,
      priority: Priority.max,
    );
  }

  /// Fired when RSSI drops below −75 dBm (inhaler getting far)
  Future<void> showFarAwayAlert() async {
    await _show(
      id: 1002,
      title: 'BreathLink — Inhaler Far 📡',
      body: 'Your inhaler is getting out of range. Move closer.',
      importance: Importance.high,
      priority: Priority.high,
    );
  }

  /// Fired when RSSI drops below −85 dBm (inhaler very far / forgotten)
  Future<void> showCriticalRssiAlert() async {
    await _show(
      id: 1003,
      title: 'BreathLink — Critical ❌',
      body: 'You may have forgotten your inhaler! It is out of range.',
      importance: Importance.max,
      priority: Priority.max,
    );
  }

  /// Cancel a specific notification by ID
  Future<void> cancel(int id) async {
    await _plugin.cancel(id);
  }

  /// Cancel all active notifications
  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
