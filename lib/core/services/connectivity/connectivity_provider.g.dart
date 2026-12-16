// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'connectivity_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `true` while the device has a network connection (Wi-Fi, mobile, ethernet...).
///
/// Note: this only says a network is connected, not that the internet is reachable.

@ProviderFor(isOnline)
final isOnlineProvider = IsOnlineProvider._();

/// `true` while the device has a network connection (Wi-Fi, mobile, ethernet...).
///
/// Note: this only says a network is connected, not that the internet is reachable.

final class IsOnlineProvider extends $FunctionalProvider<AsyncValue<bool>, bool, Stream<bool>>
    with $FutureModifier<bool>, $StreamProvider<bool> {
  /// `true` while the device has a network connection (Wi-Fi, mobile, ethernet...).
  ///
  /// Note: this only says a network is connected, not that the internet is reachable.
  IsOnlineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isOnlineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isOnlineHash();

  @$internal
  @override
  $StreamProviderElement<bool> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<bool> create(Ref ref) {
    return isOnline(ref);
  }
}

String _$isOnlineHash() => r'bd3c8e36471681c69e5b784871f69b4d78dad7b5';
