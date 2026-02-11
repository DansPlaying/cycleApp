import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cycleapp/src/data/models/prediction_model.dart';

/// Service for handling push notifications (FCM) and local notifications
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize the notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Request permissions
    await _requestPermissions();

    // Initialize local notifications
    await _initializeLocalNotifications();

    // Setup FCM handlers
    _setupFCMHandlers();

    _isInitialized = true;
    log('NotificationService: initialized');
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    final settings = await _fcm.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    log('NotificationService: permission status = ${settings.authorizationStatus}');
  }

  /// Initialize local notifications plugin
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channels for Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }
  }

  /// Create Android notification channels
  Future<void> _createNotificationChannels() async {
    const periodChannel = AndroidNotificationChannel(
      'period_reminders',
      'Recordatorios de Período',
      description: 'Notificaciones sobre tu próximo período',
      importance: Importance.high,
    );

    const fertileChannel = AndroidNotificationChannel(
      'fertile_window',
      'Ventana Fértil',
      description: 'Notificaciones sobre tu ventana fértil',
      importance: Importance.high,
    );

    const dailyChannel = AndroidNotificationChannel(
      'daily_tracking',
      'Seguimiento Diario',
      description: 'Recordatorios para registrar tus síntomas',
      importance: Importance.defaultImportance,
    );

    final androidPlugin =
        _localNotifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(periodChannel);
      await androidPlugin.createNotificationChannel(fertileChannel);
      await androidPlugin.createNotificationChannel(dailyChannel);
    }
  }

  /// Setup FCM message handlers
  void _setupFCMHandlers() {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background/terminated messages
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Check for initial message (app opened from terminated state)
    _checkInitialMessage();
  }

  /// Handle FCM message when app is in foreground
  void _handleForegroundMessage(RemoteMessage message) {
    log('NotificationService: received foreground message: ${message.messageId}');

    // Show local notification for foreground messages
    if (message.notification != null) {
      showLocalNotification(
        title: message.notification!.title ?? 'Vitaloria',
        body: message.notification!.body ?? '',
        channelId: 'period_reminders',
      );
    }
  }

  /// Handle when user taps on a notification
  void _handleMessageOpenedApp(RemoteMessage message) {
    log('NotificationService: notification tapped: ${message.messageId}');
    // Handle navigation based on message data
    // This can be expanded to navigate to specific screens
  }

  /// Check for initial message when app is opened from terminated state
  Future<void> _checkInitialMessage() async {
    final initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      log('NotificationService: app opened from notification: ${initialMessage.messageId}');
      // Handle navigation
    }
  }

  /// Handle local notification tapped
  void _onNotificationTapped(NotificationResponse response) {
    log('NotificationService: local notification tapped: ${response.payload}');
    // Handle navigation based on payload
  }

  /// Get FCM token for the device
  Future<String?> getToken() async {
    try {
      final token = await _fcm.getToken();
      log('NotificationService: FCM token = $token');
      return token;
    } catch (e) {
      log('NotificationService: error getting token: $e');
      return null;
    }
  }

  /// Subscribe to a topic for targeted notifications
  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
    log('NotificationService: subscribed to topic: $topic');
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
    log('NotificationService: unsubscribed from topic: $topic');
  }

  /// Show a local notification
  Future<void> showLocalNotification({
    required String title,
    required String body,
    String channelId = 'period_reminders',
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _getChannelName(channelId),
      channelDescription: _getChannelDescription(channelId),
      importance: Importance.high,
      priority: Priority.high,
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

    await _localNotifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
  }

  /// Schedule a notification for a specific time
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String channelId = 'period_reminders',
    String? payload,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      _getChannelName(channelId),
      channelDescription: _getChannelDescription(channelId),
      importance: Importance.high,
      priority: Priority.high,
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

    await _localNotifications.zonedSchedule(
      id,
      title,
      body,
      _convertToTZDateTime(scheduledDate),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );

    log('NotificationService: scheduled notification for $scheduledDate');
  }

  /// Schedule period reminder notifications based on predictions
  Future<void> schedulePeriodReminders({
    required List<PredictionModel> predictions,
    int daysBefore = 2,
  }) async {
    // Cancel existing period reminders
    await cancelNotificationsByChannel('period_reminders');

    for (final prediction in predictions) {
      if (prediction.type == PredictionType.period) {
        final startDate = prediction.predictedRange.start;
        final reminderDate = startDate.subtract(Duration(days: daysBefore));

        // Only schedule if reminder date is in the future
        if (reminderDate.isAfter(DateTime.now())) {
          await scheduleNotification(
            id: startDate.millisecondsSinceEpoch ~/ 1000,
            title: 'Recordatorio de Período',
            body: 'Tu período podría comenzar en $daysBefore días',
            scheduledDate: reminderDate,
            channelId: 'period_reminders',
            payload: 'period_reminder',
          );
        }
      }
    }
  }

  /// Schedule fertile window notifications
  Future<void> scheduleFertileWindowReminders({
    required List<PredictionModel> predictions,
  }) async {
    // Cancel existing fertile window reminders
    await cancelNotificationsByChannel('fertile_window');

    for (final prediction in predictions) {
      if (prediction.type == PredictionType.fertile) {
        final startDate = prediction.predictedRange.start;
        // Only schedule if start date is in the future
        if (startDate.isAfter(DateTime.now())) {
          await scheduleNotification(
            id: (startDate.millisecondsSinceEpoch ~/ 1000) + 1,
            title: 'Ventana Fértil',
            body: 'Tu ventana fértil comienza hoy',
            scheduledDate: startDate,
            channelId: 'fertile_window',
            payload: 'fertile_window',
          );
        }
      }
    }
  }

  /// Schedule daily tracking reminder
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    // Cancel existing daily reminder
    await _localNotifications.cancel(0);

    final now = DateTime.now();
    var scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

    // If time has passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await scheduleNotification(
      id: 0,
      title: 'Seguimiento Diario',
      body: 'No olvides registrar cómo te sientes hoy',
      scheduledDate: scheduledDate,
      channelId: 'daily_tracking',
      payload: 'daily_tracking',
    );
  }

  /// Cancel all scheduled notifications for a specific channel
  Future<void> cancelNotificationsByChannel(String channelId) async {
    // Note: flutter_local_notifications doesn't support canceling by channel
    // This would need custom tracking of notification IDs per channel
    // For now, we'll rely on the notification IDs being unique per type
    log('NotificationService: cancel by channel not fully implemented');
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _localNotifications.cancelAll();
    log('NotificationService: cancelled all notifications');
  }

  /// Cancel a specific notification by ID
  Future<void> cancelNotification(int id) async {
    await _localNotifications.cancel(id);
    log('NotificationService: cancelled notification $id');
  }

  /// Convert DateTime to TZDateTime for scheduling
  /// Using a simplified approach without timezone package
  dynamic _convertToTZDateTime(DateTime dateTime) {
    // flutter_local_notifications expects TZDateTime
    // For simplicity, we use the local timezone
    return dateTime;
  }

  String _getChannelName(String channelId) {
    switch (channelId) {
      case 'period_reminders':
        return 'Recordatorios de Período';
      case 'fertile_window':
        return 'Ventana Fértil';
      case 'daily_tracking':
        return 'Seguimiento Diario';
      default:
        return 'Notificaciones';
    }
  }

  String _getChannelDescription(String channelId) {
    switch (channelId) {
      case 'period_reminders':
        return 'Notificaciones sobre tu próximo período';
      case 'fertile_window':
        return 'Notificaciones sobre tu ventana fértil';
      case 'daily_tracking':
        return 'Recordatorios para registrar tus síntomas';
      default:
        return 'Notificaciones de la aplicación';
    }
  }
}
