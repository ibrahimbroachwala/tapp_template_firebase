import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/sign_in_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/purchases/presentation/screens/paywall_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/feedback/presentation/screens/feedback_screen.dart';
import 'navigator_key.dart';
import 'routes.dart';

export 'navigator_key.dart';

part 'app_router.g.dart';

/// The app's router.
///
/// Redirect rules:
/// - not signed in and not a guest → Sign in
/// - signed in and on Sign in → Home
/// - guests may open Sign in from Settings (it shows a close button)
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Re-runs `redirect` when the user or guest mode changes, without rebuilding the router.
  final refresh = ValueNotifier(0);
  ref.listen(currentUserProvider, (_, _) => refresh.value++);
  ref.listen(guestModeProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: Routes.home,
    refreshListenable: refresh,
    // Sends a PostHog `$screen` event for every route, named after the route's `name`.
    observers: [PosthogObserver()],
    redirect: (context, state) {
      final signedIn = ref.read(currentUserProvider) != null;
      final guest = ref.read(guestModeProvider);
      final onSignIn = state.matchedLocation == Routes.signIn;

      if (!signedIn && !guest) return onSignIn ? null : Routes.signIn;
      if (signedIn && onSignIn) return Routes.home;
      return null;
    },
    routes: [
      GoRoute(path: Routes.home, name: 'home', builder: (_, _) => const HomeScreen()),
      GoRoute(path: Routes.signIn, name: 'sign_in', builder: (_, _) => const SignInScreen()),
      GoRoute(path: Routes.settings, name: 'settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: Routes.feedback, name: 'feedback', builder: (_, _) => const FeedbackScreen()),
      GoRoute(
        path: Routes.paywall,
        name: 'paywall',
        pageBuilder: (_, state) => MaterialPage(
          fullscreenDialog: true,
          name: 'paywall',
          child: PaywallScreen(source: state.uri.queryParameters['source'] ?? 'unknown'),
        ),
      ),
    ],
  );
}
