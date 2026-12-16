import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vibration/vibration.dart';

import '../prefs/prefs_service.dart';

part 'haptics.g.dart';

/// Short vibrations for taps and successes. Respects the Settings toggle.
///
///   ref.read(hapticsProvider).tap();
class Haptics {
  const Haptics({required this.enabled});

  final bool enabled;

  /// A light tick, for buttons and toggles.
  Future<void> tap() => _vibrate(duration: 10, amplitude: 60);

  /// A stronger buzz, for "done!" moments.
  Future<void> success() => _vibrate(duration: 30, amplitude: 160);

  Future<void> _vibrate({required int duration, required int amplitude}) async {
    if (!enabled) return;
    try {
      if (await Vibration.hasVibrator()) {
        await Vibration.vibrate(duration: duration, amplitude: amplitude);
      }
    } catch (_) {
      // Haptics are a nice-to-have; ignore devices that can't vibrate.
    }
  }
}

/// The Settings switch. Defaults to on.
@Riverpod(keepAlive: true)
class HapticsEnabled extends _$HapticsEnabled {
  @override
  bool build() => ref.watch(prefsServiceProvider).getBool(PrefsKeys.hapticsEnabled) ?? true;

  Future<void> toggle(bool value) async {
    state = value;
    await ref.read(prefsServiceProvider).setBool(PrefsKeys.hapticsEnabled, value);
  }
}

@riverpod
Haptics haptics(Ref ref) => Haptics(enabled: ref.watch(hapticsEnabledProvider));
