import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../config/app_config.dart';
import '../../config/env.dart';
import '../../logging/app_logger.dart';

part 'analytics_service.g.dart';

/// The one place the app talks to PostHog: events, users, and error tracking.
/// (Never Firebase Analytics.)
///
/// Every method is a safe no-op when POSTHOG_API_KEY is not set, so screens can
/// call it without checks.
class AnalyticsService {
  AnalyticsService([Posthog? posthog]) : _posthog = posthog ?? Posthog();

  final Posthog _posthog;
  bool _enabled = false;

  /// Sets up PostHog. Called once in main.dart, before runApp: `PostHogWidget`
  /// (session replay) reads the config when it is first built.
  Future<void> init() async {
    if (!Env.hasPostHog) return;

    final config = PostHogConfig(Env.posthogApiKey)
      ..host = Env.posthogHost
      ..debug = kDebugMode
      ..captureApplicationLifecycleEvents =
          true // Application Opened / Backgrounded
      ..sessionReplay = AppConfig.enableSessionReplay && !kDebugMode;

    // Error tracking: PostHog hooks FlutterError.onError and PlatformDispatcher.onError
    // itself, and records native (iOS/Android) crashes on the next launch.
    config.errorTrackingConfig
      ..captureFlutterErrors = true
      ..capturePlatformDispatcherErrors = true
      ..captureNativeExceptions = true;

    // Session replay never records text or images (privacy first).
    config.sessionReplayConfig
      ..maskAllTexts = true
      ..maskAllImages = true;

    await _posthog.setup(config);
    _enabled = true;
  }

  bool get isEnabled => _enabled;

  /// Logs an event without waiting for it: `analytics.track(AnalyticsEvents.x, {'key': value})`.
  /// From widgets and notifiers, `ref.track(...)` (core/extensions) does the same.
  void track(String event, [Map<String, Object>? properties]) => unawaited(capture(event, properties: properties));

  /// Like [track], but returns a Future, for when the order matters (e.g. before [reset]).
  Future<void> capture(String event, {Map<String, Object>? properties}) async {
    if (!_enabled) return;
    await _posthog.capture(eventName: event, properties: properties);
  }

  /// Links events to the signed-in user. Safe to call again on every launch.
  Future<void> identify({required String userId, String? email, String? name}) async {
    if (!_enabled) return;
    await _posthog.identify(
      userId: userId,
      userProperties: {
        if (email != null && email.isNotEmpty) 'email': email,
        if (name != null && name.isNotEmpty) 'name': name,
        // Lets you filter out simulator/debug users with PostHog's "internal & test users" filter.
        if (kDebugMode) r'$internal_or_test_user': true,
      },
    );
  }

  /// Call on sign-out, so the next user on this device starts fresh.
  Future<void> reset() async {
    if (!_enabled) return;
    await _posthog.reset();
  }

  /// Sends a caught error to PostHog error tracking.
  Future<void> captureError(Object error, StackTrace? stackTrace, [String? message]) async {
    if (!_enabled) return;
    try {
      await _posthog.captureException(error: error, stackTrace: stackTrace, properties: {'message': ?message});
    } catch (e) {
      // Never let error reporting throw.
      AppLogger.w('PostHog captureException failed: $e');
    }
  }

  // --- Surveys ---
  // Our own screens can answer a PostHog "API" survey, so responses show up in
  // PostHog → Surveys → Results next to the user, device and session replay.
  // (Popup surveys created in PostHog need none of this: the SDK shows them itself.)

  /// Call when the survey screen opens.
  Future<void> surveyShown(String surveyId) => capture('survey shown', properties: {r'$survey_id': surveyId});

  /// Call when the survey screen closes without an answer.
  Future<void> surveyDismissed(String surveyId) async {
    if (!_enabled) return;
    await _posthog.capture(
      eventName: 'survey dismissed',
      properties: {r'$survey_id': surveyId},
      userProperties: {'\$survey_dismissed/$surveyId': true},
    );
  }

  /// Sends one response. [answers] are in the survey's question order (null = skipped),
  /// as text: ratings like "4", choices by their label in PostHog.
  Future<void> surveySent(String surveyId, List<String?> answers) async {
    if (!_enabled) return;
    await _posthog.capture(
      eventName: 'survey sent',
      properties: {
        r'$survey_id': surveyId,
        r'$survey_submission_id': const Uuid().v4(),
        r'$survey_completed': true,
        // PostHog's index-based format: $survey_response, $survey_response_1, $survey_response_2, ...
        for (final (index, answer) in answers.indexed)
          (index == 0 ? r'$survey_response' : '\$survey_response_$index'): ?answer,
      },
      // Marks the person as having answered, so PostHog's targeting can skip them.
      userProperties: {'\$survey_responded/$surveyId': true},
    );
  }

  /// PostHog feature flags, e.g. to roll out a feature to some users only.
  Future<bool> isFeatureEnabled(String flag) async {
    if (!_enabled) return false;
    return _posthog.isFeatureEnabled(flag);
  }
}

/// Created in main.dart and passed in with `analyticsServiceProvider.overrideWithValue(...)`.
@Riverpod(keepAlive: true)
AnalyticsService analyticsService(Ref ref) =>
    throw UnimplementedError('analyticsServiceProvider is overridden in main.dart');
