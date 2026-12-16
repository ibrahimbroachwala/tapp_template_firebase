// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sign-in / sign-out actions with loading + error state for the UI.
///
/// Watch it for the state (`AsyncLoading` while signing in, `AsyncError` on failure).
/// Navigation is NOT done here: signing in changes `currentUserProvider`, and the
/// router's redirect moves the user to the right screen.
///
/// keepAlive: the sign-in screen is closed by the redirect while a sign-in is
/// still finishing, which would otherwise dispose this controller mid-call.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Sign-in / sign-out actions with loading + error state for the UI.
///
/// Watch it for the state (`AsyncLoading` while signing in, `AsyncError` on failure).
/// Navigation is NOT done here: signing in changes `currentUserProvider`, and the
/// router's redirect moves the user to the right screen.
///
/// keepAlive: the sign-in screen is closed by the redirect while a sign-in is
/// still finishing, which would otherwise dispose this controller mid-call.
final class AuthControllerProvider extends $AsyncNotifierProvider<AuthController, void> {
  /// Sign-in / sign-out actions with loading + error state for the UI.
  ///
  /// Watch it for the state (`AsyncLoading` while signing in, `AsyncError` on failure).
  /// Navigation is NOT done here: signing in changes `currentUserProvider`, and the
  /// router's redirect moves the user to the right screen.
  ///
  /// keepAlive: the sign-in screen is closed by the redirect while a sign-in is
  /// still finishing, which would otherwise dispose this controller mid-call.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'f234ccac610d71836e92cbf3db3f93b87f5d12b6';

/// Sign-in / sign-out actions with loading + error state for the UI.
///
/// Watch it for the state (`AsyncLoading` while signing in, `AsyncError` on failure).
/// Navigation is NOT done here: signing in changes `currentUserProvider`, and the
/// router's redirect moves the user to the right screen.
///
/// keepAlive: the sign-in screen is closed by the redirect while a sign-in is
/// still finishing, which would otherwise dispose this controller mid-call.

abstract class _$AuthController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element as $ClassProviderElement<AnyNotifier<AsyncValue<void>, void>, AsyncValue<void>, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
