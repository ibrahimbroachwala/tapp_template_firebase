import 'package:in_app_review/in_app_review.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../config/app_config.dart';
import '../../logging/app_logger.dart';
import '../analytics/analytics_events.dart';
import '../analytics/analytics_service.dart';
import '../prefs/prefs_service.dart';

part 'review_service.g.dart';

/// Store ratings.
///
/// - [maybeAskForReview]: call right after a "happy moment" (a goal reached, a task
///   done). It only asks when the rules below allow, and the OS may still decide not
///   to show the prompt (iOS shows it at most 3 times a year).
/// - [openStoreListing]: for the "Rate the app" button in Settings. Always opens the store.
class ReviewService {
  ReviewService(this._prefs, this._analytics);

  final PrefsService _prefs;
  final AnalyticsService _analytics;

  /// Don't ask before the user has opened the app this many times.
  static const minLaunches = 3;

  /// At most this many asks ever, and never within [minGap] of the last one.
  static const maxAsks = 3;
  static const minGap = Duration(days: 60);

  /// Returns true when the OS was asked to show the prompt. Never throws.
  Future<bool> maybeAskForReview() async {
    try {
      final launches = _prefs.getInt(PrefsKeys.launchCount) ?? 0;
      final asks = _prefs.getInt(PrefsKeys.reviewAskCount) ?? 0;
      final lastAsked = DateTime.tryParse(_prefs.getString(PrefsKeys.reviewLastAskedAt) ?? '');
      final now = DateTime.now();

      if (launches < minLaunches || asks >= maxAsks) return false;
      if (lastAsked != null && now.difference(lastAsked) < minGap) return false;

      final review = InAppReview.instance;
      if (!await review.isAvailable()) return false;

      // Save first: if the OS call hangs or fails we still won't ask again right away.
      await _prefs.setInt(PrefsKeys.reviewAskCount, asks + 1);
      await _prefs.setString(PrefsKeys.reviewLastAskedAt, now.toIso8601String());
      await review.requestReview();
      await _analytics.capture(AnalyticsEvents.reviewRequested);
      return true;
    } catch (error, stackTrace) {
      AppLogger.e('Review prompt failed', error, stackTrace);
      return false;
    }
  }

  /// Opens the app's store page (where users can write a review). Never throws.
  Future<void> openStoreListing() async {
    try {
      await InAppReview.instance.openStoreListing(
        appStoreId: AppConfig.appStoreId.isEmpty ? null : AppConfig.appStoreId,
      );
      await _analytics.capture(AnalyticsEvents.storeListingOpened);
    } catch (error, stackTrace) {
      AppLogger.e('Could not open store listing', error, stackTrace);
    }
  }
}

@Riverpod(keepAlive: true)
ReviewService reviewService(Ref ref) =>
    ReviewService(ref.watch(prefsServiceProvider), ref.watch(analyticsServiceProvider));
