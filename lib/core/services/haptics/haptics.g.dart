// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'haptics.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The Settings switch. Defaults to on.

@ProviderFor(HapticsEnabled)
final hapticsEnabledProvider = HapticsEnabledProvider._();

/// The Settings switch. Defaults to on.
final class HapticsEnabledProvider extends $NotifierProvider<HapticsEnabled, bool> {
  /// The Settings switch. Defaults to on.
  HapticsEnabledProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hapticsEnabledProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hapticsEnabledHash();

  @$internal
  @override
  HapticsEnabled create() => HapticsEnabled();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<bool>(value));
  }
}

String _$hapticsEnabledHash() => r'948d28f6a959c940158bf38a880bb258fce0fa84';

/// The Settings switch. Defaults to on.

abstract class _$HapticsEnabled extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<bool, bool>, bool, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(haptics)
final hapticsProvider = HapticsProvider._();

final class HapticsProvider extends $FunctionalProvider<Haptics, Haptics, Haptics> with $Provider<Haptics> {
  HapticsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'hapticsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$hapticsHash();

  @$internal
  @override
  $ProviderElement<Haptics> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Haptics create(Ref ref) {
    return haptics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Haptics value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Haptics>(value));
  }
}

String _$hapticsHash() => r'5611eb3e9f03b4f85e0c656ecf37668d12d1ac0a';
