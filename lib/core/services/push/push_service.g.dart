// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Created in main.dart (it knows whether Firebase started) and passed in with an override.

@ProviderFor(pushService)
final pushServiceProvider = PushServiceProvider._();

/// Created in main.dart (it knows whether Firebase started) and passed in with an override.

final class PushServiceProvider extends $FunctionalProvider<PushService, PushService, PushService>
    with $Provider<PushService> {
  /// Created in main.dart (it knows whether Firebase started) and passed in with an override.
  PushServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushServiceHash();

  @$internal
  @override
  $ProviderElement<PushService> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  PushService create(Ref ref) {
    return pushService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PushService value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<PushService>(value));
  }
}

String _$pushServiceHash() => r'71be92247bdeefb0ace706f1f9d9d9541a348df3';

/// Whether notifications are allowed. Refresh with `ref.invalidate(notificationsGrantedProvider)`.

@ProviderFor(notificationsGranted)
final notificationsGrantedProvider = NotificationsGrantedProvider._();

/// Whether notifications are allowed. Refresh with `ref.invalidate(notificationsGrantedProvider)`.

final class NotificationsGrantedProvider extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether notifications are allowed. Refresh with `ref.invalidate(notificationsGrantedProvider)`.
  NotificationsGrantedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationsGrantedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationsGrantedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return notificationsGranted(ref);
  }
}

String _$notificationsGrantedHash() => r'947e972dfd6c6098109f6e5894111354e3bf1748';
