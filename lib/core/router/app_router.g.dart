// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The app's router.
///
/// Redirect rules:
/// - not signed in and not a guest → Sign in
/// - signed in and on Sign in → Home
/// - guests may open Sign in from Settings (it shows a close button)

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// The app's router.
///
/// Redirect rules:
/// - not signed in and not a guest → Sign in
/// - signed in and on Sign in → Home
/// - guests may open Sign in from Settings (it shows a close button)

final class RouterProvider extends $FunctionalProvider<GoRouter, GoRouter, GoRouter> with $Provider<GoRouter> {
  /// The app's router.
  ///
  /// Redirect rules:
  /// - not signed in and not a guest → Sign in
  /// - signed in and on Sign in → Home
  /// - guests may open Sign in from Settings (it shows a close button)
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<GoRouter>(value));
  }
}

String _$routerHash() => r'2c5fa249db053f583e1b47469f66e209e0cf74b8';
