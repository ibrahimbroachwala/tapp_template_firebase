/// App-wide constants that are not secret. Change these for every new app.
abstract final class AppConfig {
  /// Shown in the share text, feedback email subject, etc.
  static const appName = 'Tapp Template';

  /// Numeric Apple ID from App Store Connect (App Information → Apple ID).
  /// Needed by "Rate app" on iOS. Leave empty until the app exists.
  static const appStoreId = '';

  /// Store pages, used by "Share app".
  static const appStoreUrl = 'https://apps.apple.com/app/id$appStoreId';
  static const playStoreUrl = 'https://play.google.com/store/apps/details?id=in.tappstudio.template';

  /// Legal + support.
  static const privacyPolicyUrl = 'https://example.com/privacy';
  static const termsUrl = 'https://example.com/terms';
  static const supportEmail = 'support@example.com';

  /// RevenueCat entitlement that unlocks premium (Dashboard → Product catalog → Entitlements).
  static const premiumEntitlementId = 'premium';

  /// Force update: users below this version cannot dismiss the update dialog.
  /// Null = soft updates only (the dialog can be postponed).
  static const String? minAppVersion = null;

  /// PostHog "API" survey that stores in-app feedback (Settings → Send feedback).
  /// Empty = "Send feedback" opens an email to [supportEmail] instead.
  /// Setup: README → PostHog → In-app feedback.
  static const feedbackSurveyId = '';

  /// PostHog session replay. Off by default; texts and images are masked when on.
  static const enableSessionReplay = false;
}
