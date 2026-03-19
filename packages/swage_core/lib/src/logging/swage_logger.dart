import 'package:flutter/foundation.dart';

/// Log level for [SwageLogger].
enum SwageLogLevel { debug, info, warning, error }

/// A simple structured logger for Swage packages.
///
/// In debug mode all levels are printed. In release mode only
/// [SwageLogLevel.warning] and above are emitted.
///
/// ```dart
/// final log = SwageLogger('UserRepository');
/// log.info('Fetching user', {'id': userId});
/// log.error('Fetch failed', error: e, stackTrace: st);
/// ```
class SwageLogger {
  SwageLogger(this.tag);

  final String tag;

  static SwageLogLevel minimumLevel = kDebugMode
      ? SwageLogLevel.debug
      : SwageLogLevel.warning;

  /// Override to pipe logs into Crashlytics, Sentry, etc.
  static void Function(SwageLogEntry entry)? externalSink;

  void debug(String message, [Map<String, Object?>? context]) =>
      _log(SwageLogLevel.debug, message, context);

  void info(String message, [Map<String, Object?>? context]) =>
      _log(SwageLogLevel.info, message, context);

  void warning(String message, [Map<String, Object?>? context]) =>
      _log(SwageLogLevel.warning, message, context);

  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, Object?>? context,
  }) {
    final entry = SwageLogEntry(
      level: SwageLogLevel.error,
      tag: tag,
      message: message,
      context: context,
      error: error,
      stackTrace: stackTrace,
      timestamp: DateTime.now(),
    );
    _emit(entry);
  }

  void _log(SwageLogLevel level, String message, Map<String, Object?>? context) {
    if (level.index < minimumLevel.index) return;
    _emit(SwageLogEntry(
      level: level,
      tag: tag,
      message: message,
      context: context,
      timestamp: DateTime.now(),
    ));
  }

  void _emit(SwageLogEntry entry) {
    if (kDebugMode) {
      final prefix = switch (entry.level) {
        SwageLogLevel.debug   => '🔍',
        SwageLogLevel.info    => 'ℹ️ ',
        SwageLogLevel.warning => '⚠️ ',
        SwageLogLevel.error   => '🔴',
      };
      final ctx = entry.context != null ? ' ${entry.context}' : '';
      debugPrint('$prefix [${entry.tag}] ${entry.message}$ctx');
      if (entry.error != null) debugPrint('   Error: ${entry.error}');
      if (entry.stackTrace != null) debugPrint('   $entry.stackTrace');
    }
    externalSink?.call(entry);
  }
}

/// A single log entry emitted by [SwageLogger].
class SwageLogEntry {
  const SwageLogEntry({
    required this.level,
    required this.tag,
    required this.message,
    required this.timestamp,
    this.context,
    this.error,
    this.stackTrace,
  });

  final SwageLogLevel level;
  final String tag;
  final String message;
  final DateTime timestamp;
  final Map<String, Object?>? context;
  final Object? error;
  final StackTrace? stackTrace;
}
