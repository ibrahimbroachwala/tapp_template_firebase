// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Created in main.dart and passed in with `analyticsServiceProvider.overrideWithValue(...)`.

@ProviderFor(analyticsService)
final analyticsServiceProvider = AnalyticsServiceProvider._();

/// Created in main.dart and passed in with `analyticsServiceProvider.overrideWithValue(...)`.

final class AnalyticsServiceProvider extends $FunctionalProvider<AnalyticsService, AnalyticsService, AnalyticsService>
    with $Provider<AnalyticsService> {
  /// Created in main.dart and passed in with `analyticsServiceProvider.overrideWithValue(...)`.
  AnalyticsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsServiceHash();

  @$internal
  @override
  $ProviderElement<AnalyticsService> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AnalyticsService create(Ref ref) {
    return analyticsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AnalyticsService value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AnalyticsService>(value));
  }
}

String _$analyticsServiceHash() => r'1c90df83f872553db2e9560968276d2740e4ef31';
