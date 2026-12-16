/// PostHog event names. Keep them snake_case and add new ones here,
/// so the names in PostHog stay consistent.
abstract final class AnalyticsEvents {
  static const appOpened = 'app_opened';

  static const signInStarted = 'sign_in_started'; // props: method
  static const signInCompleted = 'sign_in_completed'; // props: method
  static const signInFailed = 'sign_in_failed'; // props: method, error
  static const signedOut = 'signed_out';
  static const guestModeStarted = 'guest_mode_started';

  static const paywallShown = 'paywall_shown'; // props: source
  static const purchaseCompleted = 'purchase_completed'; // props: plan
  static const purchaseFailed = 'purchase_failed'; // props: plan, error
  static const purchasesRestored = 'purchases_restored'; // props: premium

  static const reviewRequested = 'review_requested';
  static const storeListingOpened = 'store_listing_opened';
  static const appShared = 'app_shared'; // props: outcome
  static const feedbackOpened = 'feedback_opened'; // props: opened
  static const themeChanged = 'theme_changed'; // props: theme
  static const notificationsPermission = 'notifications_permission'; // props: granted
}
