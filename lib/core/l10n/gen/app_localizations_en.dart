// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tapp Template';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get signInTitle => 'Welcome';

  @override
  String get signInSubtitle => 'Sign in to sync your data across devices.';

  @override
  String get signInWithGoogle => 'Continue with Google';

  @override
  String get signInWithApple => 'Continue with Apple';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get homeTitle => 'Home';

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeGuest => 'Hello, guest';

  @override
  String get homeStartHere => 'This is your Home screen. Start building your app here.';

  @override
  String get goPremium => 'Go Premium';

  @override
  String get youArePremium => 'You\'re Premium. Thank you!';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsHaptics => 'Haptic feedback';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get notificationsOn => 'On';

  @override
  String get notificationsOff => 'Tap to turn on';

  @override
  String get notificationsUnavailable => 'Not set up';

  @override
  String get notificationsDenied => 'Notifications are off. Turn them on in your phone\'s Settings.';

  @override
  String get settingsPremium => 'Premium';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get restoreSuccess => 'Purchases restored.';

  @override
  String get restoreNothing => 'No purchases to restore.';

  @override
  String get settingsSupport => 'Support';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get shareApp => 'Share the app';

  @override
  String shareAppMessage(String appName, String iosUrl, String androidUrl) {
    return 'I\'m using $appName. Get it here:\niOS: $iosUrl\nAndroid: $androidUrl';
  }

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get feedbackTitle => 'Send feedback';

  @override
  String get feedbackIntro => 'Found a bug or have an idea? We read every message.';

  @override
  String get feedbackTypeLabel => 'What is it about?';

  @override
  String get feedbackTypeBug => 'Bug';

  @override
  String get feedbackTypeIdea => 'Idea';

  @override
  String get feedbackTypeOther => 'Other';

  @override
  String get feedbackMessageLabel => 'Your message';

  @override
  String get feedbackMessageHint => 'A feature you\'d like, or something we could do better';

  @override
  String get feedbackBugHint => 'What happened, and what did you expect?';

  @override
  String get feedbackMessageRequired => 'Please write a message.';

  @override
  String get feedbackSubmit => 'Send';

  @override
  String get feedbackThanks => 'Thanks for the feedback!';

  @override
  String get feedbackEmailInstead => 'Email us instead';

  @override
  String feedbackNoEmailApp(String email) {
    return 'No email app found. Write to us at $email';
  }

  @override
  String feedbackEmailSubject(String appName, String version) {
    return '$appName feedback (v$version)';
  }

  @override
  String feedbackEmailBody(String version, String device, String system) {
    return '\n\n\n---\nApp version: $version\nDevice: $device\nSystem: $system';
  }

  @override
  String get settingsLegal => 'Legal';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get settingsAccount => 'Account';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage => 'You can sign back in at any time.';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get guestAccount => 'You\'re using the app as a guest.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get paywallTitle => 'Go Premium';

  @override
  String get paywallSubtitle => 'Unlock everything and support the app.';

  @override
  String get paywallFeature1 => 'All premium features';

  @override
  String get paywallFeature2 => 'No limits';

  @override
  String get paywallFeature3 => 'Support an independent developer';

  @override
  String get paywallSubscribe => 'Continue';

  @override
  String get paywallRestore => 'Restore';

  @override
  String get paywallNotConfigured => 'Purchases aren\'t set up yet. Add your RevenueCat keys to keys.json.';

  @override
  String get paywallNoPlans => 'No plans available right now. Please try again later.';

  @override
  String get purchaseSuccess => 'Welcome to Premium!';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planAnnual => 'Yearly';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String planPerWeek(String price) {
    return '$price / week';
  }

  @override
  String planPerMonth(String price) {
    return '$price / month';
  }

  @override
  String planPerYear(String price) {
    return '$price / year';
  }

  @override
  String planOneTime(String price) {
    return '$price once';
  }

  @override
  String get retry => 'Try again';

  @override
  String get offlineBanner => 'You\'re offline';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'No internet connection. Please try again.';

  @override
  String errorNotConfigured(String service) {
    return '$service isn\'t set up yet. See the README.';
  }

  @override
  String get errorUnsupportedPlatform => 'This isn\'t available on this device.';

  @override
  String get errorSignInFailed => 'Couldn\'t sign you in. Please try again.';

  @override
  String get errorPurchaseFailed => 'The purchase didn\'t go through. You haven\'t been charged.';
}
