# Tapp Template — Firebase

A Flutter starter template using **clean architecture**, **Riverpod 3** and **Firebase**. Sign-in, analytics, purchases, push, settings and release scripts are already wired up, so a new app starts at "build the feature" instead of "set up the plumbing".

> There's a matching template for Supabase: `tapp_template_supabase`. The two share all code except the backend.

## What's inside

| Area | What you get |
|---|---|
| Architecture | Feature-first clean architecture: `core/` + `features/<name>/{data,domain,presentation}` |
| State | Riverpod 3 with code generation (`@riverpod`), riverpod_lint |
| Navigation | go_router, with auth/guest redirects and PostHog screen tracking |
| Auth | Firebase Auth. **Google** and **Apple** native sign-in, plus guest mode |
| Analytics + errors | **PostHog only**: events, users, error tracking, optional session replay (masked) |
| Purchases | RevenueCat with a simple paywall (plans, buy, restore), and an `isPremiumProvider` |
| Push | Firebase Cloud Messaging + local notifications |
| UI | Material 3 light/dark theme (`material_ui`), Google Fonts, toasts, offline banner |
| Localization | `flutter gen-l10n`, English to start, `context.l10n.xyz` |
| Settings screen | Theme, haptics, notifications, premium/restore, rate, share, feedback, privacy/terms, version, sign in/out |
| Feedback | In-app feedback form (bug / idea / other + message) stored in **PostHog Surveys**, plus PostHog popup surveys (NPS, ratings) set up from the dashboard |
| Helpers | In-app review (gated), share, haptics, connectivity, logger, upgrader (soft/force update) |
| Tooling | FVM-pinned Flutter, launcher icons, native splash, package_rename, build scripts, fastlane uploads (TestFlight, Play internal/production) and store listings from `store/` |
| iOS | Swift Package Manager only (no CocoaPods) |

No tests are included, by design.

## Folder map

```
lib/
  main.dart                  Boot: splash, Firebase (auth + push), prefs, PostHog, RevenueCat, runApp
  app.dart                   MaterialApp.router: theme, l10n, toasts, update dialog, offline banner
  firebase_options.dart      Placeholder. Replace it with `flutterfire configure`
  core/
    config/env.dart          Keys from keys.json (--dart-define-from-file)
    config/app_config.dart   App name, store ids, legal URLs, support email, entitlement id
    errors/                  AppException types + localized messages
    extensions/              Shorthands: context.colors / textTheme / isDark, ref.track / ref.haptics
    l10n/                    arb/app_en.arb (strings), gen/ (generated), context.l10n
    logging/app_logger.dart  AppLogger.d/i/w/e (errors also go to PostHog)
    router/                  routes.dart (paths) + app_router.dart (go_router + redirects)
    theme/                   colors, spacing/radius tokens, light/dark theme, AppTextStyles (named fonts), theme-mode provider
    services/                analytics, prefs, review, share, haptics, connectivity, push, feedback
    utils/                   open_url.dart (links / mail), spacing.dart (verticalSpace / horizontalSpace)
    widgets/                 AppButton, AppCard, AppImage, AppToast, SocialSignInButton, OfflineBanner
  features/
    auth/                    domain (AppUser, AuthRepository) · data (Firebase) · presentation (sign-in, providers)
    purchases/               domain (Plan, PurchasesRepository) · data (RevenueCat) · presentation (paywall)
    home/                    Placeholder home screen
    settings/                Settings screen
    feedback/                In-app feedback form (answers a PostHog survey)
scripts/                     gen, icons_splash, clean, build_android_apk, build_android_appbundle, build_ios
fastlane/                    Fastfile: upload builds and store listings (see Release builds)
store/                       App Store + Google Play listing text, uploaded by fastlane
Gemfile                      Ruby tools (fastlane)
assets/icon/                 App icon + splash source images (placeholders)
```

**Adding a feature:** create `lib/features/<name>/` with `domain/` (entities + repository interface), `data/` (the implementation that calls Firebase, with a `@riverpod` provider) and `presentation/` (screens, widgets, providers/controllers). Add its route in `core/router/`.

**UI building blocks.** Screens are built from these so the look can change in one place:

| Use | Instead of | Notes |
|---|---|---|
| `AppButton.primary / .secondary / .text(label:, onPressed:, icon:, loading:)` | `FilledButton`, `OutlinedButton`, `TextButton` | Shape and height come from the theme. `loading` shows a spinner and disables it. |
| `AppCard(child:, onTap:, selected:)` | `Card` | `selected: true/false` draws a selection border (paywall plans). |
| `AppImage(source, width:, height:, circle:, fallback:)` | `Image.network`, `CachedNetworkImage`, `SvgPicture` | Picks the loader from the source: network/asset, PNG/SVG. Has a placeholder and an error fallback. |
| `verticalSpace(AppSpacing.lg)`, `EdgeInsets.all(AppSpacing.xl)` | `SizedBox(height: 16)`, raw numbers | `AppSpacing` (4–32) and `AppRadius` live in `core/theme/app_spacing.dart`. |
| `context.textTheme.titleMedium`, `context.styles.price` | `TextStyle(fontFamily: …)` | See section 13, Fonts. |

**Shortcuts.** `import '…/core/extensions/extensions.dart';` gives you all of these (plus `context.l10n` and `context.styles`):

| Write | Instead of |
|---|---|
| `context.colors.primary` | `Theme.of(context).colorScheme.primary` |
| `context.textTheme.bodyLarge` | `Theme.of(context).textTheme.bodyLarge` |
| `context.theme`, `context.isDark` | `Theme.of(context)`, `Theme.of(context).brightness == Brightness.dark` |
| `context.screenWidth`, `context.screenSize`, `context.safePadding` | `MediaQuery.sizeOf(context).width`, `MediaQuery.paddingOf(context)` |
| `context.hideKeyboard()` | `FocusManager.instance.primaryFocus?.unfocus()` |
| `textTheme.titleLarge?.bold`, `?.semiBold`, `?.withColor(c)` | `?.copyWith(fontWeight: FontWeight.bold)`, `?.copyWith(color: c)` |
| `ref.track(AnalyticsEvents.x, {'key': value})` | `ref.read(analyticsServiceProvider).capture(AnalyticsEvents.x, properties: {...})` |
| `ref.haptics.tap()`, `ref.analytics.identify(...)` | `ref.read(hapticsProvider).tap()` |

`ref.track` / `ref.haptics` work on both `WidgetRef` (widgets) and `Ref` (notifiers, providers). They read the provider, so use them in callbacks, not in `build`. After an `await` the screen may be gone, so read the service first: `final analytics = ref.analytics; await buy(); analytics.track(...)`.

For a very custom design, change the tokens (`app_colors.dart`, `app_spacing.dart`), the theme (`app_theme.dart`) and the inside of these widgets. Screens don't need to change.

---

## 1. Getting started

**Prerequisites:** [FVM](https://fvm.app), Xcode, Android Studio.

```bash
fvm install            # installs the Flutter version pinned in .fvmrc
fvm flutter pub get
cp keys.example.json keys.json
scripts/gen.sh         # localizations + Riverpod code
fvm flutter run --dart-define-from-file=keys.json
```

In VS Code, the included `.vscode/launch.json` already passes `--dart-define-from-file=keys.json`.

The app **runs with no keys at all**. Each service whose key is missing is switched off and named in the debug console. Fill the keys in one service at a time using the sections below.

## 2. Create a new app from the template

1. On GitHub, click **Use this template**, then clone your new repo.
2. **Rename** the app name and bundle / application id. Edit `package_rename_config.yaml`, then run:
   ```bash
   fvm dart run package_rename
   ```
   - Set `override_old_package` to the current id (`in.tappstudio.template`) so the old Android folder gets cleaned up.
   - Then check that the first line of `android/app/src/main/kotlin/.../MainActivity.kt` uses the new package (`in` needs backticks: ``package `in`.tappstudio.myapp``).
3. **Dart package name**: change `name:` in `pubspec.yaml`. Imports in `lib/` are relative, so nothing else needs to change.
4. Edit `lib/core/config/app_config.dart`: app name, store URLs, privacy/terms URLs, support email.
5. Edit `appTitle` in `lib/core/l10n/arb/app_en.arb`.
6. Replace the images in `assets/icon/` and run `scripts/icons_splash.sh` (see section 10).

## 3. keys.json

All third-party keys live in `keys.json` (gitignored), and the app reads them at compile time through `lib/core/config/env.dart`:

```json
{
  "POSTHOG_API_KEY": "phc_...",
  "POSTHOG_HOST": "https://us.i.posthog.com",
  "REVENUECAT_IOS_API_KEY": "appl_...",
  "REVENUECAT_ANDROID_API_KEY": "goog_...",
  "GOOGLE_IOS_CLIENT_ID": "1234-ios.apps.googleusercontent.com",
  "GOOGLE_WEB_CLIENT_ID": "1234-web.apps.googleusercontent.com"
}
```

A value that is empty or starts with `REPLACE_` counts as not set. All of these are client-side keys that ship inside the app; never put a secret (service-account JSON, secret API key) here. Firebase's own config is not in keys.json: `flutterfire configure` writes it to `lib/firebase_options.dart`.

## 4. Firebase

Firebase powers sign-in and push. Until it's configured the app still runs: guest mode works, the sign-in buttons say Firebase isn't set up, and push is off.

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com). **Don't enable Google Analytics**: this template uses PostHog.
2. **Authentication → Sign-in method**: enable **Google** and **Apple** (details below). Do this *before* the next step, so the iOS config includes the Google client id.
3. Generate the config. This replaces the placeholder `lib/firebase_options.dart`:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure --platforms=android,ios
   ```
   Re-run it whenever you add SHA-1 fingerprints or change providers.

## 5. Google Sign-In

1. **Firebase → Authentication → Sign-in method → Google**: enable it. This creates the Web OAuth client for you.
   Open **Web SDK configuration** and copy the **Web client ID** into `GOOGLE_WEB_CLIENT_ID` (the `serverClientId`, which Android needs to get an ID token).
2. **Android**: Firebase → Project settings → your Android app → **Add fingerprint**: add the **SHA-1** of the debug key and of your release/upload key. If you use Play App Signing, add the SHA-1 from Play Console → App integrity too. Then run `flutterfire configure` again.
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```
3. **iOS**: open the `GoogleService-Info.plist` that flutterfire downloaded (or download it from Project settings → your iOS app):
   - copy `CLIENT_ID` into `GOOGLE_IOS_CLIENT_ID`,
   - in `ios/Runner/Info.plist`, replace `com.googleusercontent.apps.REPLACE_WITH_REVERSED_IOS_CLIENT_ID` with its `REVERSED_CLIENT_ID`.

   If the plist has no `CLIENT_ID`, Google wasn't enabled yet when you ran flutterfire: enable it and run `flutterfire configure` again.

## 6. Apple Sign-In (iOS)

The Apple button only shows on iOS. It uses FlutterFire's own `AppleAuthProvider`, which handles the nonce and the user's name, so there is no extra package.

1. [Apple Developer](https://developer.apple.com/account/resources/identifiers) → Identifiers → your App ID → enable **Sign in with Apple**. (The entitlement is already in `ios/Runner/Runner.entitlements`.)
2. In Xcode, open `ios/Runner.xcworkspace` → Runner → **Signing & Capabilities** and choose your team.
3. **Firebase → Authentication → Sign-in method → Apple**: enable it. Native iOS sign-in doesn't need the Services ID, key or redirect fields (those are for web/Android).

Apple only shares the user's name on their first sign-in. Firebase saves it as the user's `displayName` at that moment.

## 7. PostHog (analytics + error tracking)

PostHog is the only analytics tool here; there is no Firebase Analytics.

1. Create a project at [posthog.com](https://posthog.com).
2. **Project settings**: copy the **Project API key** (`phc_…`) into `POSTHOG_API_KEY`. Set `POSTHOG_HOST` to `https://us.i.posthog.com` or `https://eu.i.posthog.com` to match your region.
3. Turn on **Error tracking** in PostHog. The app already sends Flutter errors, uncaught Dart errors, native crashes, and anything logged with `AppLogger.e`.
4. Optional **session replay**: set `AppConfig.enableSessionReplay = true` and enable recordings in PostHog. Texts and images are always masked.

Usage:
```dart
ref.track(AnalyticsEvents.paywallShown, {'source': 'home'});            // in widgets and notifiers
analytics.track(AnalyticsEvents.purchaseCompleted, {'plan': plan.id}); // after an await (see Shortcuts)
```
Add event names to `core/services/analytics/analytics_events.dart`. Users are identified on sign-in and reset on sign-out (`identitySyncProvider`). Debug builds are flagged `$internal_or_test_user`.

### In-app feedback (PostHog Surveys)

**Settings → Send feedback** opens a form for bugs, feature requests and ideas: a category (Bug / Idea / Other) and a message. Feature requests go under Idea. Each response goes to a PostHog survey, so you read them in **PostHog → Surveys → Results**, next to the user, app version, device and (if on) their session replay. Responses sent offline are queued and sent later.

Set it up once per app:
1. **PostHog → Surveys → New survey**. Under **Presentation** choose **API** (the app draws the form, PostHog only stores answers).
2. Add exactly these questions, **in this order** (the app sends answers by position):
   1. **Single choice** with the choices `Bug`, `Idea`, `Other`, spelled exactly like that
   2. **Open text** (e.g. "Your message")
3. **Launch** the survey and copy its ID (the last part of the survey's URL) into `AppConfig.feedbackSurveyId` in `lib/core/config/app_config.dart`.

Until `feedbackSurveyId` is set (or without a PostHog key), **Send feedback** opens an email to `AppConfig.supportEmail` instead. The form also has an "Email us instead" link.

There's no star rating on purpose: it looks like a store rating, and people who feel they've already rated the app are less likely to rate it in the store. Ask for store reviews with `ReviewService` after good moments instead (section 11).

To change the questions, edit `lib/features/feedback/presentation/screens/feedback_screen.dart` and keep the survey's questions in the same order.

**Popup surveys need no code.** Surveys are on in the PostHog SDK and the app already has `PosthogObserver`, so any survey you create in PostHog with the **Popover** presentation (NPS, "rate this feature", …) shows in the app with no release. Target it by event (e.g. after `purchase_completed`), by screen, or by user property.

## 8. RevenueCat (purchases)

1. Create the products in **App Store Connect** (subscriptions / in-app purchases) and **Play Console** (subscriptions / products).
2. At [revenuecat.com](https://www.revenuecat.com), create a project, then add:
   - an **App Store** app (bundle id + In-App Purchase key from App Store Connect),
   - a **Play Store** app (package name + service account credentials).
3. **Product catalog**:
   - **Entitlement** `premium` (or change `AppConfig.premiumEntitlementId`) with your products attached.
   - **Offering** `default`, marked as **current**, with packages (`$rc_monthly`, `$rc_annual`, `$rc_lifetime`…). The paywall shows them in this order.
4. **API keys**: copy the public SDK keys into `REVENUECAT_IOS_API_KEY` (`appl_…`) and `REVENUECAT_ANDROID_API_KEY` (`goog_…`).
5. Test with a Sandbox Apple ID (iOS) or a license tester account (Android).

Usage:
```dart
final isPremium = ref.watch(isPremiumProvider).value ?? false;
context.push('${Routes.paywall}?source=home');
```
RevenueCat users follow the signed-in user automatically: logIn on sign-in, logOut on sign-out.

## 9. Push notifications (Firebase Cloud Messaging)

Uses the Firebase project from section 4.

1. **iOS:** create an **APNs Authentication Key** (.p8) at Apple Developer → Keys, then upload it in Firebase → Project settings → Cloud Messaging → Apple app configuration. The Push Notifications entitlement and the `remote-notification` background mode are already set.
2. Users turn notifications on from **Settings → Notifications**, which shows the OS permission prompt.

The template uses FCM's current registration API (`register()` + `onRegistered`, firebase_messaging 17.2+; `getToken` is deprecated). The opt-in flags it needs are already set in `AndroidManifest.xml` and `Info.plist`. The id arrives in `PushService._onRegistered`: send it to your backend there (see the `TODO`), e.g. to Firestore or a Cloud Function, to target the device.

## 10. App icon and splash

Replace the placeholders in `assets/icon/`:

| File | Use | Size |
|---|---|---|
| `app_icon.png` | iOS + legacy Android icon (no transparency) | 1024×1024 |
| `app_icon_foreground.png` | Android adaptive icon foreground (keep the logo inside the middle ~66%) | 1024×1024, transparent |
| `splash_logo.png` | Native splash logo | ~768×768, transparent |

Change the colors in the `flutter_launcher_icons` / `flutter_native_splash` sections of `pubspec.yaml`, then run:

```bash
scripts/icons_splash.sh
```

The Android **notification icon** is a placeholder bell in `android/app/src/main/res/drawable/ic_notification.xml`. Replace it with a white, transparent-background version of your logo (Android Studio → New → Vector Asset imports an SVG).

## 11. Store ids, rating and updates

- `AppConfig.appStoreId`: the numeric Apple ID (App Store Connect → App Information). "Rate the app" on iOS needs it.
- **Review prompt:** call `ref.read(reviewServiceProvider).maybeAskForReview()` after a happy moment. It only asks after 3+ launches, at most 3 times, and 60+ days apart.
- **Updates:** `upgrader` compares the installed version with the store version and shows a dialog. For a **forced** update, set `AppConfig.minAppVersion` (e.g. `'1.2.0'`); users below it can't dismiss the dialog.

## 12. Localization

Strings live in `lib/core/l10n/arb/app_en.arb`. Use them with `context.l10n.signInTitle`.

- **Add a string:** add it to `app_en.arb`, then run `scripts/gen.sh`.
- **Add a language:** create `app_<code>.arb` (e.g. `app_hi.arb`) with the same keys, then run `scripts/gen.sh`. Then add the locale to `CFBundleLocalizations` in `ios/Runner/Info.plist`.

## 13. Fonts

Fonts are set in `lib/core/theme/` and nowhere else. Screens only use roles, never a font name.

| Where | What | Default |
|---|---|---|
| `app_fonts.dart` → `AppFonts.heading` | Heading font (display, headline, `titleLarge`, which includes app bar titles) | Poppins |
| `app_fonts.dart` → `AppFonts.body` | Body font (everything else: body, labels, buttons) | Inter |
| `app_text_styles.dart` → `AppTextStyles` | Named styles for special text Material has no role for | `price` (paywall) |

**In widgets:**
```dart
Text('Hello', style: context.textTheme.titleMedium)              // normal text: a TextTheme role
Text(price, style: context.styles.price)                         // special text: a named style
Text('Hi', style: textTheme.bodyMedium?.copyWith(fontSize: 13))   // one-off tweak: copyWith on a role
```
Don't call `GoogleFonts.x()` or set `fontFamily` in a widget. It bypasses the theme, so that text won't follow a font change.

**Change fonts:** set `AppFonts.heading` / `AppFonts.body` to any Google Font name, spelled as on fonts.google.com (e.g. `'DM Sans'`). Use the same one twice for a single-font app.

**Add a named style** (e.g. a big counter or Arabic text): add a field to `AppTextStyles`, set it in `AppTextStyles.of`, and add it to `copyWith` and `lerp`:
```dart
counter: GoogleFonts.robotoMono(fontSize: 72, fontWeight: FontWeight.w700, color: colors.onSurface),
arabic: GoogleFonts.amiri(fontSize: 26, height: 1.9, color: colors.onSurface),
```

**One area with its own font** (e.g. onboarding): wrap it in `Theme(data: Theme.of(context).copyWith(textTheme: ...), child: ...)`.

**A brand font that isn't on Google Fonts:** add the files under `flutter: fonts:` in `pubspec.yaml` (one entry per weight, with `weight: 500` etc.), then use `base.apply(fontFamily: 'Brand')` in `_textTheme` and `TextStyle(fontFamily: 'Brand', ...)` in `AppTextStyles`. Check the font's licence covers apps.

**Ship fonts offline:** `google_fonts` downloads each font on first use. For release, download the `.ttf` files from [fonts.google.com](https://fonts.google.com) (keep Google's file names, e.g. `Poppins-SemiBold.ttf`), put them in `assets/google_fonts/`, add that folder under `flutter: assets:` in `pubspec.yaml`, and set `GoogleFonts.config.allowRuntimeFetching = false;` in `main.dart`.

## 14. Release builds

### Android signing
```bash
keytool -genkey -v -keystore ~/keys/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
cp android/key.properties.example android/key.properties   # then fill it in
```
`android/key.properties` and keystores are gitignored. Without them, release builds are signed with the debug key, which is fine for testing but not accepted by Google Play.

### iOS signing
Open `ios/Runner.xcworkspace` in Xcode → Runner → Signing & Capabilities, and select your team.

### App Store privacy
- **Privacy manifest:** `ios/Runner/PrivacyInfo.xcprivacy` declares what the template collects (email, name, user ID from sign-in; product interaction and crash data for PostHog; purchase history for RevenueCat; UserDefaults access). Review it for each app: remove what you don't use and add what you do. Then fill in **App Store Connect → App Privacy** to match.
- **Export compliance:** `ITSAppUsesNonExemptEncryption = false` is set in `Info.plist`, because the app only uses standard HTTPS. App Store Connect then stops asking about encryption on every upload. Change it if you add your own encryption.

### Scripts

All scripts use the FVM-pinned Flutter when FVM is installed, and work from any folder.

| Script | What it does |
|---|---|
| `scripts/gen.sh` | `flutter gen-l10n` + `build_runner build`. Use `--watch` to keep rebuilding while you code |
| `scripts/icons_splash.sh` | Generates launcher icons + native splash from `assets/icon/` |
| `scripts/clean.sh` | `flutter clean`, `pub get`, then `gen.sh` |
| `scripts/build_android_apk.sh` | Release APK → `build/app/outputs/flutter-apk/app-release.apk` |
| `scripts/build_android_appbundle.sh` | Release App Bundle for Play → `build/app/outputs/bundle/release/app-release.aab` |
| `scripts/build_ios.sh` | Release `.ipa` for App Store Connect → `build/ios/ipa/` |
| `bundle exec fastlane …` | Build and upload to TestFlight / Play. See **Upload with fastlane** below |

Release builds use `--dart-define-from-file=keys.json --obfuscate --split-debug-info=build/symbols/<platform>`. Keep `build/symbols/` from each release so you can de-obfuscate stack traces.

### Upload with fastlane

[fastlane](https://fastlane.tools) builds with the scripts above, then uploads. It runs on your Mac (Intel or Apple Silicon) with your own Xcode signing, so there's no certificates repo or CI to set up.

| Command | Does |
|---|---|
| `bundle exec fastlane ios beta` | `build_ios.sh`, then uploads to **TestFlight**. Submit the same build for App Store review in App Store Connect. |
| `bundle exec fastlane android internal` | `build_android_appbundle.sh`, then uploads to Play **internal testing** |
| `bundle exec fastlane android production` | Uploads to Play **production as a draft**: review it and press **Roll out** in the Play Console |
| `bundle exec fastlane android production rollout:0.2` | Uploads to production and releases it to **20%** of users (raise it later in the Play Console) |

These upload only the build. Listing text is uploaded separately from `store/` (see **Store listings** below); screenshots and release notes stay in App Store Connect / the Play Console.

**One-time setup**
1. Ruby 3.3 or newer (`ruby -v`; macOS's built-in Ruby is too old, use [rbenv](https://github.com/rbenv/rbenv) or Homebrew). Then `bundle install` in the project folder, and commit the `Gemfile.lock` it creates.
2. fastlane needs a UTF-8 locale: add `export LANG=en_US.UTF-8` and `export LC_ALL=en_US.UTF-8` to `~/.zshrc`.
3. `cp fastlane/.env.example fastlane/.env` (gitignored) and fill it in with the two keys below.

**Before each upload**, raise the build number in `pubspec.yaml` (`version: 1.0.0+1` → `1.0.0+2`). Both stores reject a build number they have already received.

**Play Store limits fastlane can't skip:**
- The app must already exist in the Play Console, and its **first** `.aab` must be uploaded by hand (any track). After that, fastlane can upload.
- New personal developer accounts must run a closed test (12+ testers for 14 days) before Google allows production. Until then, use `internal`.

### Store keys

One key per store, used for both build uploads and store listings. Keep the key files **outside the repo** (e.g. `~/.keys/`); `fastlane/.env` only holds their paths and IDs, and it is gitignored.

| | App Store (iOS) | Google Play (Android) |
|---|---|---|
| Key | App Store Connect API key (`.p8` file) | Google Cloud service account (`.json` file) |
| `.env` settings | `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_PATH` | `PLAY_JSON_KEY_PATH` |
| Access it needs | Role **App Manager** | Builds: **Release to testing tracks** and **Release to production**. Listings: **Manage store presence** |
| One key for all your apps? | Yes, it covers the whole team | Yes, invite it once with account permissions, or per app |

**App Store Connect API key**
1. App Store Connect → **Users and Access → Integrations → App Store Connect API** → **Team Keys** → **+**. (The first time, the Account Holder has to request API access.)
2. Name it (e.g. "fastlane"), role **App Manager**, **Generate**.
3. Copy the **Issuer ID** (above the table) into `ASC_ISSUER_ID` and the key's **Key ID** into `ASC_KEY_ID`.
4. **Download** the `AuthKey_<id>.p8` file (you can only download it once), move it to `~/.keys/`, and set `ASC_KEY_PATH` to its full path.

**Google Play service account**
1. [Google Cloud Console](https://console.cloud.google.com) → pick or create a project → **APIs & Services → Library** → enable **Google Play Android Developer API**.
2. **IAM & Admin → Service accounts → Create service account** (e.g. "fastlane"). No Google Cloud roles are needed.
3. Open it → **Keys → Add key → Create new key → JSON**. Move the downloaded file to `~/.keys/` and set `PLAY_JSON_KEY_PATH` to its full path.
4. Play Console → **Users and permissions → Invite new users** → paste the service account's email. Under **App permissions** add your app (or use **Account permissions** for all apps) with **Release to production, exclude devices, and use Play App Signing**, **Release apps to testing tracks** and **Manage store presence**. **Invite user**.
5. It can take a few hours (sometimes up to a day) before Google accepts the new key. If uploads fail with a permission error right after setup, wait and retry.

Check a key without uploading anything: `bundle exec fastlane run validate_play_store_json_key json_key:<path>` for Play. For Apple, `bundle exec fastlane ios metadata` stops with a clear error if the key is wrong.

### Store listings

The listing text lives in [`store/`](store/README.md), so it's versioned and reviewed like code. Screenshots stay in the store consoles.

| Command | Does |
|---|---|
| `bundle exec fastlane check_store` | Checks every text against the store's character limits and warns about leftover template text. No keys needed. |
| `bundle exec fastlane ios metadata` | Uploads `store/ios` (name, subtitle, description, keywords, promotional text, URLs, copyright) to App Store Connect. Uses the version from `pubspec.yaml`, creating it in App Store Connect if needed. Doesn't submit for review. |
| `bundle exec fastlane android metadata` | Uploads `store/android` (title, short and full description) to Google Play. Goes live after Google's review of the listing. |

Both run `check_store` first. A file you delete is left unchanged in the store. Add languages as folders named with the store's locale code (`de-DE`, `fr-FR`, …). For an app that's already live, copy the current text into `store/` before the first upload.

## Notes

- **Flutter 3.50 + `material_ui`:** since Flutter 3.47, `package:flutter/material.dart` is deprecated in favor of the `material_ui` package, so this template imports `package:material_ui/material_ui.dart`.
- **flutter_svg** is held at 2.5.x, because 2.6 conflicts with `flutter_launcher_icons` 0.14 (`cli_util`). Bump it once that's fixed.
- **Generated code** (`*.g.dart`, `lib/core/l10n/gen/`) is committed, so a fresh clone builds right away. Run `scripts/gen.sh` after you change providers or strings.
- **Spacing:** use `verticalSpace(AppSpacing.lg)` / `horizontalSpace(AppSpacing.sm)` from `core/utils/spacing.dart` instead of bare `SizedBox`es.
- **Formatting:** `dart format` uses 120 columns (`formatter: page_width` in `analysis_options.yaml`).
- **Android compileSdk 37 + desugaring:** required by flutter_local_notifications 23 (set in `android/app/build.gradle.kts`).
- **in_app_review** still applies the Kotlin Gradle Plugin, so the build prints a KGP warning. That's harmless until the plugin migrates.

## License

MIT. See [LICENSE](LICENSE).
