import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../firebase_options.dart';
import '../../logging/app_logger.dart';

part 'push_service.g.dart';

/// Runs in a separate isolate when a push arrives while the app is in the
/// background or closed. Must be a top-level function.
///
/// Messages with a `notification` payload are shown by the OS automatically;
/// handle data-only messages here if you send them.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

/// Push notifications with Firebase Cloud Messaging (FCM).
///
/// - iOS shows pushes in the foreground through FCM's presentation options.
/// - Android doesn't show them in the foreground, so we show them with
///   flutter_local_notifications on a high-importance channel.
///
/// The permission is not requested at launch: call [requestPermission] at a
/// moment where the user understands why (Settings → Notifications here).
class PushService {
  PushService({required this.isAvailable});

  /// False when Firebase isn't configured (placeholder firebase_options.dart).
  final bool isAvailable;

  final _localNotifications = FlutterLocalNotificationsPlugin();

  static const _androidChannel = AndroidNotificationChannel(
    'default_channel',
    'General',
    description: 'General notifications',
    importance: Importance.high,
  );

  /// Sets up listeners. Called once after runApp (not awaited). Never prompts.
  Future<void> init() async {
    if (!isAvailable) return;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      await _localNotifications.initialize(
        settings: const InitializationSettings(
          // White-on-transparent status-bar icon: android/app/src/main/res/drawable/ic_notification.xml
          android: AndroidInitializationSettings('@drawable/ic_notification'),
          // FCM asks for permission on iOS; don't ask twice.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel);

      final messaging = FirebaseMessaging.instance;
      await messaging.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
      FirebaseMessaging.onMessage.listen(_showForegroundNotification);
      messaging.onRegistered.listen(_onRegistered);

      // If permission was granted in an earlier session, register again (it's cheap and idempotent).
      if (await isPermissionGranted()) await _register();
    } catch (error, stackTrace) {
      AppLogger.e('Push init failed', error, stackTrace);
    }
  }

  Future<bool> isPermissionGranted() async {
    if (!isAvailable) return false;
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return _granted(settings.authorizationStatus);
  }

  /// Shows the OS permission prompt (iOS, and Android 13+). Returns true when granted.
  Future<bool> requestPermission() async {
    if (!isAvailable) return false;
    final settings = await FirebaseMessaging.instance.requestPermission();
    final granted = _granted(settings.authorizationStatus);
    if (granted) await _register();
    return granted;
  }

  /// Registers this app instance with FCM. The id arrives on `onRegistered`.
  ///
  /// This is FCM's current API (firebase_messaging 17.2+; `getToken` is deprecated).
  /// It needs the opt-in flags already set in AndroidManifest.xml
  /// (`firebase_messaging_installation_id_enabled`) and Info.plist
  /// (`FirebaseMessagingInstallationIdEnabled`).
  Future<void> _register() async {
    try {
      await FirebaseMessaging.instance.register();
    } catch (error, stackTrace) {
      AppLogger.e('FCM register failed', error, stackTrace);
    }
  }

  /// [installationId] is the Firebase Installation ID (FID): the target for
  /// sending a push to this device.
  void _onRegistered(String installationId) {
    AppLogger.d('FCM installation id: $installationId');
    // TODO: send the id to your backend (e.g. a `device_tokens` table) to target this device.
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null || !Platform.isAndroid) return;
    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  static bool _granted(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional;
}

/// Created in main.dart (it knows whether Firebase started) and passed in with an override.
@Riverpod(keepAlive: true)
PushService pushService(Ref ref) => throw UnimplementedError('pushServiceProvider is overridden in main.dart');

/// Whether notifications are allowed. Refresh with `ref.invalidate(notificationsGrantedProvider)`.
@riverpod
Future<bool> notificationsGranted(Ref ref) => ref.watch(pushServiceProvider).isPermissionGranted();
