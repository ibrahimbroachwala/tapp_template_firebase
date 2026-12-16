import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'prefs_service.g.dart';

/// Every shared_preferences key in one place, so none are mistyped or reused.
abstract final class PrefsKeys {
  static const themeMode = 'theme_mode';
  static const hapticsEnabled = 'haptics_enabled';
  static const guestMode = 'guest_mode';
  static const launchCount = 'launch_count';
  static const reviewAskCount = 'review_ask_count';
  static const reviewLastAskedAt = 'review_last_asked_at';

  static const all = {themeMode, hapticsEnabled, guestMode, launchCount, reviewAskCount, reviewLastAskedAt};
}

/// Small key-value storage for settings and flags.
///
/// Uses [SharedPreferencesWithCache], the API shared_preferences recommends now:
/// values are loaded once at startup, so reads are synchronous.
class PrefsService {
  PrefsService(this._prefs);

  final SharedPreferencesWithCache _prefs;

  /// Loads the stored values. Call once in main.dart, before runApp.
  static Future<PrefsService> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: PrefsKeys.all),
    );
    return PrefsService(prefs);
  }

  bool? getBool(String key) => _prefs.getBool(key);
  int? getInt(String key) => _prefs.getInt(key);
  String? getString(String key) => _prefs.getString(key);

  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);
  Future<void> setString(String key, String value) => _prefs.setString(key, value);
  Future<void> remove(String key) => _prefs.remove(key);

  /// Counts app launches (used by the review prompt). Called once per launch in main.dart.
  Future<void> incrementLaunchCount() => setInt(PrefsKeys.launchCount, (getInt(PrefsKeys.launchCount) ?? 0) + 1);
}

/// Created in main.dart and passed in with `prefsServiceProvider.overrideWithValue(...)`.
@Riverpod(keepAlive: true)
PrefsService prefsService(Ref ref) => throw UnimplementedError('prefsServiceProvider is overridden in main.dart');
