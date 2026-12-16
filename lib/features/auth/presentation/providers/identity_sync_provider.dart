import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/logging/app_logger.dart';
import '../../../../core/services/analytics/analytics_events.dart';
import '../../../purchases/data/revenuecat_purchases_repository.dart';
import 'auth_providers.dart';
import '../../../../core/extensions/extensions.dart';

part 'identity_sync_provider.g.dart';

/// Keeps PostHog and RevenueCat on the same user as the backend:
/// - signed in (also on app launch with a saved session) → identify + RevenueCat logIn
/// - signed out → PostHog reset + RevenueCat logOut
///
/// Watched once by App, so it lives for the whole session.
@Riverpod(keepAlive: true)
void identitySync(Ref ref) {
  ref.listen(currentUserProvider, (previous, user) async {
    if (previous?.id == user?.id) return;
    final analytics = ref.analytics;
    final purchases = ref.read(purchasesRepositoryProvider);
    try {
      if (user != null) {
        await analytics.identify(userId: user.id, email: user.email, name: user.displayName);
        await purchases.logIn(user.id);
      } else if (previous != null) {
        await analytics.capture(AnalyticsEvents.signedOut); // before reset, so it's tied to the user
        await analytics.reset();
        await purchases.logOut();
      }
    } catch (error, stackTrace) {
      // Never let analytics/purchases problems break sign-in or sign-out.
      AppLogger.e('Identity sync failed', error, stackTrace);
    }
  }, fireImmediately: true);
}
