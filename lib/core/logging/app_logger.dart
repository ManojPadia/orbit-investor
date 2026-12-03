import 'package:flutter/foundation.dart';

/// The only logger in the app.
///
/// Security rule (brief 4.4): never pass portfolio values, transaction
/// details, amounts, usernames, passwords or tokens to this logger. Callers log
/// *what happened* (an endpoint, an error type), not *data*. Output is
/// compiled out of release builds, so nothing reaches device logs or crash
/// reports in production.
abstract final class AppLogger {
  static void debug(String message) => _log('DEBUG', message);
  static void warn(String message) => _log('WARN', message);
  static void error(String message) => _log('ERROR', message);

  static void _log(String level, String message) {
    if (kReleaseMode) return;
    debugPrint('[$level] $message');
  }
}
