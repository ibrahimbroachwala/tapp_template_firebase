// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revenuecat_purchases_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Created and configured in main.dart, passed in with an override.

@ProviderFor(purchasesRepository)
final purchasesRepositoryProvider = PurchasesRepositoryProvider._();

/// Created and configured in main.dart, passed in with an override.

final class PurchasesRepositoryProvider
    extends $FunctionalProvider<PurchasesRepository, PurchasesRepository, PurchasesRepository>
    with $Provider<PurchasesRepository> {
  /// Created and configured in main.dart, passed in with an override.
  PurchasesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'purchasesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$purchasesRepositoryHash();

  @$internal
  @override
  $ProviderElement<PurchasesRepository> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  PurchasesRepository create(Ref ref) {
    return purchasesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PurchasesRepository value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<PurchasesRepository>(value));
  }
}

String _$purchasesRepositoryHash() => r'c9062f5e65050c25d146c04593d70922fc636609';
