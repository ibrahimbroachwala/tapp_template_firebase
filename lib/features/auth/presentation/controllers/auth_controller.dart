import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/analytics/analytics_events.dart';
import '../../../../core/services/analytics/analytics_service.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';

part 'auth_controller.g.dart';

/// Sign-in / sign-out actions with loading + error state for the UI.
///
/// Watch it for the state (`AsyncLoading` while signing in, `AsyncError` on failure).
/// Navigation is NOT done here: signing in changes `currentUserProvider`, and the
/// router's redirect moves the user to the right screen.
///
/// keepAlive: the sign-in screen is closed by the redirect while a sign-in is
/// still finishing, which would otherwise dispose this controller mid-call.
@Riverpod(keepAlive: true)
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() {}

  Future<void> signInWithGoogle() => _signIn('google', () => ref.read(authRepositoryProvider).signInWithGoogle());

  Future<void> signInWithApple() => _signIn('apple', () => ref.read(authRepositoryProvider).signInWithApple());

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider).signOut());
    // PostHog / RevenueCat are reset by identitySyncProvider when the user becomes null.
  }

  Future<void> _signIn(String method, Future<AppUser?> Function() signIn) async {
    final analytics = ref.read(analyticsServiceProvider);
    analytics.capture(AnalyticsEvents.signInStarted, properties: {'method': method});

    state = const AsyncLoading();
    final result = await AsyncValue.guard(signIn);

    if (result case AsyncError(:final error)) {
      analytics.capture(AnalyticsEvents.signInFailed, properties: {'method': method, 'error': error.toString()});
    } else if (result.value != null) {
      analytics.capture(AnalyticsEvents.signInCompleted, properties: {'method': method});
    }
    // A null user means the user cancelled: back to idle, no error shown.
    state = result.whenData((_) {});
  }
}
