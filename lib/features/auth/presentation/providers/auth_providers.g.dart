// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The signed-in user, or null. Starts with the session restored from disk
/// (synchronously, so the router knows where to go on the first frame) and
/// updates on every sign-in / sign-out.

@ProviderFor(CurrentUser)
final currentUserProvider = CurrentUserProvider._();

/// The signed-in user, or null. Starts with the session restored from disk
/// (synchronously, so the router knows where to go on the first frame) and
/// updates on every sign-in / sign-out.
final class CurrentUserProvider extends $NotifierProvider<CurrentUser, AppUser?> {
  /// The signed-in user, or null. Starts with the session restored from disk
  /// (synchronously, so the router knows where to go on the first frame) and
  /// updates on every sign-in / sign-out.
  CurrentUserProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUserProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUserHash();

  @$internal
  @override
  CurrentUser create() => CurrentUser();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUser? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AppUser?>(value));
  }
}

String _$currentUserHash() => r'299b3c93cbf57f94c01a119d046e52902b8cfe70';

/// The signed-in user, or null. Starts with the session restored from disk
/// (synchronously, so the router knows where to go on the first frame) and
/// updates on every sign-in / sign-out.

abstract class _$CurrentUser extends $Notifier<AppUser?> {
  AppUser? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppUser?, AppUser?>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<AppUser?, AppUser?>, AppUser?, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

/// True when the user chose "Continue as guest" (remembered across launches).
/// Cleared automatically when they sign in.

@ProviderFor(GuestMode)
final guestModeProvider = GuestModeProvider._();

/// True when the user chose "Continue as guest" (remembered across launches).
/// Cleared automatically when they sign in.
final class GuestModeProvider extends $NotifierProvider<GuestMode, bool> {
  /// True when the user chose "Continue as guest" (remembered across launches).
  /// Cleared automatically when they sign in.
  GuestModeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'guestModeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$guestModeHash();

  @$internal
  @override
  GuestMode create() => GuestMode();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$guestModeHash() => r'a61d9a0c925ec46752f18dc6e1788bec91a4b4dc';

/// True when the user chose "Continue as guest" (remembered across launches).
/// Cleared automatically when they sign in.

abstract class _$GuestMode extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
