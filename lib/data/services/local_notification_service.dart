// =============================================================
//  LocalNotificationService
//  Everything about LOCAL notifications lives in this file.
//  "Local" means the app creates the notification itself, on the phone.
//  No server or internet is involved.
//
//  Lessons that use this file: 02, 03, 04, 05, 06 (and 08 for foreground push)
// =============================================================

import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

//import '../app_navigator.dart';

/// LESSON 5: Called when the user taps an action button while the app is
/// in the background, if that button doesn't open the app.
/// Like the Firebase background handler, it must be top-level and keep
/// the @pragma annotation.
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  debugPrint('🔘 [BACKGROUND ACTION] action=${response.actionId} '
      'payload=${response.payload}');
}

/// Every notification has an ID. Showing a new notification with the SAME
/// id REPLACES the old one. Different ids = separate notifications.
class NotificationIds {
  static const simple = 1;
  static const withPayload = 2;
  static const bigText = 3;
  static const withActions = 4;
  static const progress = 5;
  static const scheduled = 6;
  static const repeating = 7;
  static const addedToCart = 8;
  static const orderPlaced = 9;
}

class LocalNotificationService {
  // "Singleton" pattern: there is only ever ONE instance of this service.
  LocalNotificationService._();
  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  // ----------------------------------------------------------
  // LESSON 3: Android notification CHANNELS
  // Since Android 8, every notification must belong to a channel.
  // Users can turn channels on/off separately in system settings.
  // The channel's importance controls sound and pop-up behaviour.
  // ----------------------------------------------------------
  static const AndroidNotificationChannel generalChannel =
  AndroidNotificationChannel(
    'general', // id: never change it after release
    'General', // name: users see this in Settings
    description: 'Everyday notifications from Notifications Lab',
    importance: Importance.high, // high = sound + pop-up banner
  );

  static const AndroidNotificationChannel remindersChannel =
  AndroidNotificationChannel(
    'reminders',
    'Reminders',
    description: 'Scheduled and repeating reminders',
    importance: Importance.high,
  );

  static const AndroidNotificationChannel progressChannel =
  AndroidNotificationChannel(
    'progress',
    'Progress',
    description: 'Silent progress updates (e.g. downloads)',
    importance: Importance.low, // low = no sound, no pop-up
  );

  /// Used to show Firebase messages while the app is open (Lesson 8).
  /// The SAME id is set as the default FCM channel in AndroidManifest.xml.
  static const AndroidNotificationChannel pushChannel =
  AndroidNotificationChannel(
    'push_messages',
    'Push messages',
    description: 'Messages sent from the server',
    importance: Importance.high,
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  NotificationResponse? _launchResponse;

  // Notifications are only set up for Android and iOS. On Windows, web, etc.
  // every method below does nothing, so the app still runs there.
  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // ----------------------------------------------------------
  // SETUP: called once from main()
  // ----------------------------------------------------------
  Future<void> init() async {
    if (!_supported) return;

    // Needed for scheduling (Lesson 6).
    tz.initializeTimeZones();

    // Android: the small icon shown in the status bar.
    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS: we DON'T ask for permission here. We ask later, when the user
    // presses a button, which is better UX (Lesson 2).
    // We also register a "category" so iOS knows our action buttons (Lesson 5).
    final iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: [
        DarwinNotificationCategory(
          'lesson_actions',
          actions: [
            DarwinNotificationAction.plain(
              'mark_done',
              'Mark as done',
              options: {DarwinNotificationActionOption.foreground},
            ),
            DarwinNotificationAction.plain(
              'snooze',
              'Snooze 10s',
              options: {DarwinNotificationActionOption.foreground},
            ),
          ],
        ),
      ],
    );

    await _plugin.initialize(
      InitializationSettings(android: androidSettings, iOS: iosSettings),
      // Runs when the user taps a notification while the app is running.
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // Create our channels (Android only; iOS ignores this).
    for (final channel in [
      generalChannel,
      remindersChannel,
      progressChannel,
      pushChannel,
    ]) {
      await _android?.createNotificationChannel(channel);
    }

    // LESSON 4: Was the app OPENED by tapping a notification while it was closed?
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp ?? false) {
      _launchResponse = launchDetails!.notificationResponse;
    }
  }

  /// Called by the Home screen once the UI is ready. If a notification
  /// launched the app, we open the Details screen now.
  void handleLaunchNotification() {
    final response = _launchResponse;
    if (response == null) return;
    _launchResponse = null;
    /*openDetails(
      source: 'Local notification (opened a closed app)',
      payload: response.payload,
      actionId: response.actionId,
    );*/
  }

  // ----------------------------------------------------------
  // LESSON 2: PERMISSIONS
  // Android 13+ and iOS both need the user to allow notifications.
  // ----------------------------------------------------------
  Future<bool> requestPermission() async {
    if (!_supported) return false;
    if (Platform.isAndroid) {
      final granted = await _android?.requestNotificationsPermission();
      return granted ?? false;
    }
    if (Platform.isIOS) {
      final granted = await _ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return false;
  }

  /// Android only: are notifications currently enabled for this app?
  Future<bool?> areNotificationsEnabled() async =>
      _android?.areNotificationsEnabled();

  // ----------------------------------------------------------
  // Helper that builds NotificationDetails for both platforms.
  // ----------------------------------------------------------
  NotificationDetails _details(
      AndroidNotificationChannel channel, {
        StyleInformation? style,
        List<AndroidNotificationAction>? actions,
        String? iosCategory,
      }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        importance: channel.importance,
        priority: Priority.high,
        styleInformation: style,
        actions: actions,
      ),
      iOS: DarwinNotificationDetails(categoryIdentifier: iosCategory),
    );
  }

  // ----------------------------------------------------------
  // LESSON 3: Your first notification
  // ----------------------------------------------------------
  Future<void> showSimple() async {
    await _plugin.show(
      NotificationIds.simple, // id
      'Hello 👋', // title
      'This is your first local notification!', // body
      _details(generalChannel), // how it looks
    );
  }

  // ----------------------------------------------------------
  // ShopEase: shown when a product is added to the cart.
  // Same id every time, so a new one replaces the last instead of stacking.
  // ----------------------------------------------------------
  Future<void> showAddedToCart(String productTitle, int quantity) async {
    if (!_supported) return;
    await _plugin.show(
      NotificationIds.addedToCart,
      'Added to cart 🛒',
      '$quantity × $productTitle is in your cart.',
      _details(generalChannel),
    );
  }

  // ShopEase: shown when the order success screen opens.
  Future<void> showOrderPlaced(String orderId, String total) async {
    if (!_supported) return;
    await _plugin.show(
      NotificationIds.orderPlaced,
      'Order placed ✅',
      'Order #$orderId ($total) is confirmed. We\'ll let you know when it ships.',
      _details(generalChannel),
    );
  }

  // ----------------------------------------------------------
  // LESSON 4: Payload: extra data that comes back when the user taps
  // ----------------------------------------------------------
  Future<void> showWithPayload(String payload) async {
    await _plugin.show(
      NotificationIds.withPayload,
      'Tap me!',
      'I will open the Details screen with a secret message.',
      _details(generalChannel),
      payload: payload, // always a String; use jsonEncode for complex data
    );
  }

  /// Runs when ANY local notification (or one of its buttons) is tapped.
  void _onNotificationResponse(NotificationResponse response) {
    debugPrint('👆 Tapped: id=${response.id} action=${response.actionId} '
        'payload=${response.payload}');

    // LESSON 5: react to action buttons
    if (response.actionId == 'snooze') {
      scheduleIn(const Duration(seconds: 10));
    }

    /*openDetails(
      source: 'Local notification',
      payload: response.payload,
      actionId: response.actionId,
    );*/
  }

  // ----------------------------------------------------------
  // LESSON 5: Styles and action buttons
  // ----------------------------------------------------------
  Future<void> showBigText() async {
    const longText =
        'Notifications can show much more than one line. On Android, the '
        'BigTextStyle lets the user expand the notification to read a long '
        'message, like the start of an email or a news story. Swipe down on '
        'this notification (or drag it with two fingers) to expand it.';

    await _plugin.show(
      NotificationIds.bigText,
      'A longer message 📖',
      'Expand me to read more…',
      _details(
        generalChannel,
        style: const BigTextStyleInformation(
          longText,
          contentTitle: 'A longer message 📖',
          summaryText: 'Lesson 5',
        ),
      ),
    );
  }

  Future<void> showWithActions() async {
    await _plugin.show(
      NotificationIds.withActions,
      'Homework reminder 📚',
      'Finish the notifications exercise.',
      _details(
        generalChannel,
        iosCategory: 'lesson_actions',
        actions: const [
          AndroidNotificationAction(
            'mark_done',
            'Mark as done',
            showsUserInterface: true, // opens the app when pressed
          ),
          AndroidNotificationAction(
            'snooze',
            'Snooze 10s',
            showsUserInterface: true,
          ),
        ],
      ),
      payload: 'homework',
    );
  }

  /// Android only: a progress bar that updates. We keep showing a
  /// notification with the SAME id, so it updates instead of stacking.
  Future<void> showProgressDemo() async {
    const max = 10;
    for (var i = 0; i <= max; i++) {
      final done = i == max;
      await _plugin.show(
        NotificationIds.progress,
        'Downloading lesson pack',
        done ? 'Download complete ✅' : '$i of $max files',
        NotificationDetails(
          android: AndroidNotificationDetails(
            progressChannel.id,
            progressChannel.name,
            channelDescription: progressChannel.description,
            importance: progressChannel.importance,
            onlyAlertOnce: true, // don't buzz on every update
            showProgress: !done,
            maxProgress: max,
            progress: i,
            ongoing: !done, // can't be swiped away while running
          ),
        ),
      );
      if (!done) await Future.delayed(const Duration(milliseconds: 700));
    }
  }

  // ----------------------------------------------------------
  // LESSON 6: Scheduling
  // ----------------------------------------------------------
  Future<void> scheduleIn(Duration delay) async {
    final when = tz.TZDateTime.now(tz.local).add(delay);
    await _plugin.zonedSchedule(
      NotificationIds.scheduled,
      '⏰ Reminder',
      'You scheduled this ${delay.inSeconds} seconds ago.',
      when,
      _details(remindersChannel),
      // "inexact" doesn't need the special exact-alarm permission. Android
      // may deliver it a little late to save battery.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'scheduled',
    );
  }

  Future<void> startRepeatingEveryMinute() async {
    await _plugin.periodicallyShow(
      NotificationIds.repeating,
      '🔁 Repeating reminder',
      'This shows about once a minute. Cancel it in the app.',
      RepeatInterval.everyMinute,
      _details(remindersChannel),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: 'repeating',
    );
  }

  Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();

  Future<void> cancel(int id) => _plugin.cancel(id);

  Future<void> cancelAll() => _plugin.cancelAll();

  // ----------------------------------------------------------
  // LESSON 8: Show a Firebase message while the app is OPEN (Android).
  // Firebase does NOT show a notification by itself when the app is in
  // the foreground on Android, so we display it as a local notification.
  // ----------------------------------------------------------
  Future<void> showFromRemoteMessage(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'];
    final body = message.notification?.body ?? message.data['body'];
    if (title == null && body == null) return; // nothing to show

    await _plugin.show(
      message.hashCode, // a unique id so messages don't replace each other
      title,
      body,
      _details(pushChannel),
      payload: message.data['message'],
    );
  }
}
