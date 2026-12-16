import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/analytics/analytics_service.dart';
import '../services/haptics/haptics.dart';

/// One-liners for the services you call from callbacks all over the app.
///
///   ref.track(AnalyticsEvents.paywallShown, {'source': 'home'});
///   ref.haptics.tap();
///
/// These use `ref.read`, so call them in callbacks, initState or notifier
/// methods, not in `build` (where you would `ref.watch` instead).
///
/// After an `await`, the widget or notifier may already be gone and `ref`
/// unusable. If you log after an await, grab the service first:
///
///   final analytics = ref.analytics;
///   await doWork();
///   analytics.track(AnalyticsEvents.done);
///
/// Riverpod has two ref types (`Ref` in providers/notifiers, `WidgetRef` in
/// widgets) with no shared parent, so there is one extension for each.
extension RefX on Ref {
  /// Logs a PostHog event without waiting for it. Event names live in AnalyticsEvents.
  void track(String event, [Map<String, Object>? properties]) =>
      read(analyticsServiceProvider).track(event, properties);

  AnalyticsService get analytics => read(analyticsServiceProvider);
  Haptics get haptics => read(hapticsProvider);
}

extension WidgetRefX on WidgetRef {
  /// Logs a PostHog event without waiting for it. Event names live in AnalyticsEvents.
  void track(String event, [Map<String, Object>? properties]) =>
      read(analyticsServiceProvider).track(event, properties);

  AnalyticsService get analytics => read(analyticsServiceProvider);
  Haptics get haptics => read(hapticsProvider);
}
