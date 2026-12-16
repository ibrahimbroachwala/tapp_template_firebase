import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/prefs/prefs_service.dart';

part 'theme_mode_provider.g.dart';

/// System / light / dark, chosen in Settings and remembered across launches.
@Riverpod(keepAlive: true)
class AppThemeMode extends _$AppThemeMode {
  @override
  ThemeMode build() {
    final saved = ref.watch(prefsServiceProvider).getString(PrefsKeys.themeMode);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.system;
  }

  Future<void> select(ThemeMode mode) async {
    state = mode;
    await ref.read(prefsServiceProvider).setString(PrefsKeys.themeMode, mode.name);
  }
}
