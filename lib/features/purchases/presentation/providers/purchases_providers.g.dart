// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchases_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the user has premium. Gate features with:
///
///   final isPremium = ref.watch(isPremiumProvider).value ?? false;

@ProviderFor(isPremium)
final isPremiumProvider = IsPremiumProvider._();

/// Whether the user has premium. Gate features with:
///
///   final isPremium = ref.watch(isPremiumProvider).value ?? false;

final class IsPremiumProvider extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// Whether the user has premium. Gate features with:
  ///
  ///   final isPremium = ref.watch(isPremiumProvider).value ?? false;
  IsPremiumProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isPremiumProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isPremiumHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return isPremium(ref);
  }
}

String _$isPremiumHash() => r'd38d7e9ba051da0ad4319a7de1bbb35ab03d12ab';

/// The plans shown on the paywall.

@ProviderFor(paywallPlans)
final paywallPlansProvider = PaywallPlansProvider._();

/// The plans shown on the paywall.

final class PaywallPlansProvider extends $FunctionalProvider<AsyncValue<List<Plan>>, List<Plan>, FutureOr<List<Plan>>>
    with $FutureModifier<List<Plan>>, $FutureProvider<List<Plan>> {
  /// The plans shown on the paywall.
  PaywallPlansProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'paywallPlansProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$paywallPlansHash();

  @$internal
  @override
  $FutureProviderElement<List<Plan>> $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Plan>> create(Ref ref) {
    return paywallPlans(ref);
  }
}

String _$paywallPlansHash() => r'3243f618a3186073174037cb22a9fa0b3a5f56d7';
