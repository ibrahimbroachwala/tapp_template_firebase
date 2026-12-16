import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/logging/app_logger.dart';
import 'core/services/analytics/analytics_events.dart';
import 'core/services/analytics/analytics_service.dart';
import 'core/services/prefs/prefs_service.dart';
import 'core/services/push/push_service.dart';
import 'features/purchases/data/revenuecat_purchases_repository.dart';
import 'firebase_options.dart';

/// Boot order:
/// 1. Hold the native splash, lock orientation, log missing keys.
/// 2. Firebase (auth + push), local storage.
/// 3. PostHog (analytics + error tracking), before runApp so session replay works.
/// 4. RevenueCat.
/// 5. runApp, then push setup in the background.
///
/// Every service whose keys are missing is skipped, so the app always starts.
Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: binding);

  // Portrait only. Remove this line to support landscape.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  Env.logMissingKeys();

  // --- Backend ---
  // Without it sign-in shows "Firebase isn't set up yet" and push is off; guest mode still works.
  final firebaseReady = await _initFirebase();

  // --- Local storage ---
  final prefs = await PrefsService.create();
  await prefs.incrementLaunchCount();

  // --- Analytics + error tracking ---
  final analytics = AnalyticsService();
  try {
    // Time-boxed: a stuck platform channel must never keep the user on the splash.
    await analytics.init().timeout(const Duration(seconds: 3));
  } catch (error, stackTrace) {
    AppLogger.e('PostHog init failed', error, stackTrace);
  }
  // Errors logged with AppLogger.e also go to PostHog error tracking.
  AppLogger.onError = (error, stackTrace, message) => analytics.captureError(error, stackTrace, message);

  // --- Purchases ---
  final purchases = RevenueCatPurchasesRepository();
  try {
    await purchases.configure();
  } catch (error, stackTrace) {
    AppLogger.e('RevenueCat configure failed', error, stackTrace);
  }

  final push = PushService(isAvailable: firebaseReady);

  runApp(
    ProviderScope(
      overrides: [
        prefsServiceProvider.overrideWithValue(prefs),
        analyticsServiceProvider.overrideWithValue(analytics),
        purchasesRepositoryProvider.overrideWithValue(purchases),
        pushServiceProvider.overrideWithValue(push),
      ],
      // PostHogWidget is needed for session replay; it does nothing when replay is off.
      child: const PostHogWidget(child: App()),
    ),
  );

  // Not needed for the first frame, so not awaited.
  unawaited(analytics.capture(AnalyticsEvents.appOpened));
  unawaited(push.init());
}

/// Firebase powers auth and push notifications.
/// Returns false until `flutterfire configure` has replaced lib/firebase_options.dart.
Future<bool> _initFirebase() async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    return true;
  } catch (error) {
    AppLogger.w('Firebase not configured, sign-in and push are off: $error');
    return false;
  }
}
