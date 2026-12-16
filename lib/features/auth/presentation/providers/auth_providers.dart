import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/analytics/analytics_events.dart';
import '../../../../core/services/analytics/analytics_service.dart';
import '../../../../core/services/prefs/prefs_service.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/entities/app_user.dart';

part 'auth_providers.g.dart';

/// The signed-in user, or null. Starts with the session restored from disk
/// (synchronously, so the router knows where to go on the first frame) and
/// updates on every sign-in / sign-out.
@Riverpod(keepAlive: true)
class CurrentUser extends _$CurrentUser {
  @override
  AppUser? build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.userChanges.listen((user) {
      if (user != state) state = user;
    });
    ref.onDispose(subscription.cancel);
    return repository.currentUser;
  }
}

/// True when the user chose "Continue as guest" (remembered across launches).
/// Cleared automatically when they sign in.
@Riverpod(keepAlive: true)
class GuestMode extends _$GuestMode {
  @override
  bool build() {
    // Signing in ends guest mode.
    ref.listen(currentUserProvider, (previous, user) {
      if (user != null && state) exit();
    });
    return ref.watch(prefsServiceProvider).getBool(PrefsKeys.guestMode) ?? false;
  }

  Future<void> enter() async {
    state = true;
    await ref.read(prefsServiceProvider).setBool(PrefsKeys.guestMode, true);
    await ref.read(analyticsServiceProvider).capture(AnalyticsEvents.guestModeStarted);
  }

  Future<void> exit() async {
    state = false;
    await ref.read(prefsServiceProvider).setBool(PrefsKeys.guestMode, false);
  }
}
