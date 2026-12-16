// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'identity_sync_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps PostHog and RevenueCat on the same user as the backend:
/// - signed in (also on app launch with a saved session) → identify + RevenueCat logIn
/// - signed out → PostHog reset + RevenueCat logOut
///
/// Watched once by App, so it lives for the whole session.

@ProviderFor(identitySync)
final identitySyncProvider = IdentitySyncProvider._();

/// Keeps PostHog and RevenueCat on the same user as the backend:
/// - signed in (also on app launch with a saved session) → identify + RevenueCat logIn
/// - signed out → PostHog reset + RevenueCat logOut
///
/// Watched once by App, so it lives for the whole session.

final class IdentitySyncProvider extends $FunctionalProvider<void, void, void> with $Provider<void> {
  /// Keeps PostHog and RevenueCat on the same user as the backend:
  /// - signed in (also on app launch with a saved session) → identify + RevenueCat logIn
  /// - signed out → PostHog reset + RevenueCat logOut
  ///
  /// Watched once by App, so it lives for the whole session.
  IdentitySyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'identitySyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$identitySyncHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return identitySync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$identitySyncHash() => r'985362f99c14ee87e8873bdb62298e2059ec222c';
