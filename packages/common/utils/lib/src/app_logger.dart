import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

abstract interface class LogSink {
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  });
}

/// Prints to the console in debug builds only.
final class DebugConsoleSink implements LogSink {
  const DebugConsoleSink();

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!kDebugMode) {
      return;
    }
    final buffer = StringBuffer('[${level.name}][$tag] $message');
    if (error != null) {
      buffer.write(': $error');
    }
    if (stackTrace != null) {
      buffer.write('\n$stackTrace');
    }
    debugPrint(buffer.toString());
  }
}

/// App-wide logging entry point. A crash reporter is attached by adding a
/// [LogSink] to [sinks].
abstract final class AppLogger {
  static List<LogSink> sinks = [const DebugConsoleSink()];

  static void d(String tag, String message) =>
      _log(LogLevel.debug, tag, message);

  static void i(String tag, String message) =>
      _log(LogLevel.info, tag, message);

  static void w(
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => _log(
    LogLevel.warning,
    tag,
    message,
    error: error,
    stackTrace: stackTrace,
  );

  static void e(
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) =>
      _log(LogLevel.error, tag, message, error: error, stackTrace: stackTrace);

  static void _log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) {
    for (final sink in List.of(sinks)) {
      try {
        sink.log(level, tag, message, error: error, stackTrace: stackTrace);
      } on Object {
        // A failing sink must never take the app down or block other sinks.
      }
    }
  }
}
