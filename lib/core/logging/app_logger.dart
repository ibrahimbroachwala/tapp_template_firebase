import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// App-wide logger. Use it instead of `print`/`debugPrint`:
///
///   AppLogger.i('Signed in');
///   AppLogger.e('Purchase failed', error, stackTrace);
///
/// Errors are also forwarded to [onError] (wired to PostHog error tracking in main.dart),
/// so a caught-and-logged error still shows up in PostHog.
abstract final class AppLogger {
  static final _logger = Logger(
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 8, dateTimeFormat: DateTimeFormat.none),
    // Release builds only print warnings and errors.
    level: kReleaseMode ? Level.warning : Level.debug,
  );

  /// Set once at startup. Receives every error logged with [e].
  static void Function(Object error, StackTrace? stackTrace, String message)? onError;

  static void d(String message) => _logger.d(message);
  static void i(String message) => _logger.i(message);
  static void w(String message) => _logger.w(message);

  static void e(String message, [Object? error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
    onError?.call(error ?? message, stackTrace, message);
  }
}
