// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prefs_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Created in main.dart and passed in with `prefsServiceProvider.overrideWithValue(...)`.

@ProviderFor(prefsService)
final prefsServiceProvider = PrefsServiceProvider._();

/// Created in main.dart and passed in with `prefsServiceProvider.overrideWithValue(...)`.

final class PrefsServiceProvider extends $FunctionalProvider<PrefsService, PrefsService, PrefsService>
    with $Provider<PrefsService> {
  /// Created in main.dart and passed in with `prefsServiceProvider.overrideWithValue(...)`.
  PrefsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'prefsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$prefsServiceHash();

  @$internal
  @override
  $ProviderElement<PrefsService> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  PrefsService create(Ref ref) {
    return prefsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PrefsService value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<PrefsService>(value));
  }
}

String _$prefsServiceHash() => r'fa8d8c789441abd285075a448bd83e5ca4a1c67d';
