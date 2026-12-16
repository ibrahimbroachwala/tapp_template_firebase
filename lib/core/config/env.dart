import '../logging/app_logger.dart';

/// Third-party keys, supplied at build time from `keys.json`:
///
///   flutter run --dart-define-from-file=keys.json
///
/// Copy `keys.example.json` to `keys.json` and fill it in (keys.json is gitignored).
/// A value that is empty or still starts with `REPLACE_` counts as "not set", and the
/// service that needs it is switched off instead of crashing the app.
abstract final class Env {
  // Firebase is not configured here: `flutterfire configure` writes lib/firebase_options.dart.

  // --- PostHog ---
  static const posthogApiKey = String.fromEnvironment('POSTHOG_API_KEY');
  static const posthogHost = String.fromEnvironment('POSTHOG_HOST', defaultValue: 'https://us.i.posthog.com');

  // --- RevenueCat (public SDK keys, one per store) ---
  static const revenueCatIosApiKey = String.fromEnvironment('REVENUECAT_IOS_API_KEY');
  static const revenueCatAndroidApiKey = String.fromEnvironment('REVENUECAT_ANDROID_API_KEY');

  // --- Google Sign-In ---
  // iOS OAuth client id. Optional if GIDClientID is set in ios/Runner/Info.plist.
  static const googleIosClientId = String.fromEnvironment('GOOGLE_IOS_CLIENT_ID');
  // Web OAuth client id, passed as `serverClientId`. Android needs it to get an ID token.
  // Find it in Firebase → Authentication → Google → Web SDK configuration.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

  static bool get hasPostHog => isSet(posthogApiKey);
  static bool get hasRevenueCat => isSet(revenueCatIosApiKey) || isSet(revenueCatAndroidApiKey);
  static bool get hasGoogleSignIn => isSet(googleWebClientId);

  /// True when [value] holds a real key (not empty, not an unedited placeholder).
  static bool isSet(String value) => value.isNotEmpty && !value.startsWith('REPLACE_');

  /// Logs every key that is missing, once at startup, so a misconfigured build is obvious.
  static void logMissingKeys() {
    final keys = {
      'POSTHOG_API_KEY': posthogApiKey,
      'REVENUECAT_IOS_API_KEY': revenueCatIosApiKey,
      'REVENUECAT_ANDROID_API_KEY': revenueCatAndroidApiKey,
      'GOOGLE_WEB_CLIENT_ID': googleWebClientId,
    };
    final missing = [
      for (final e in keys.entries)
        if (!isSet(e.value)) e.key,
    ];
    if (missing.isNotEmpty) {
      AppLogger.w('Missing keys (those features are off): ${missing.join(', ')}. See README → keys.json');
    }
  }
}
