import 'package:flutter_test/flutter_test.dart';
import 'package:utils/utils.dart';

void main() {
  late List<LogSink> originalSinks;

  setUp(() => originalSinks = AppLogger.sinks);
  tearDown(() => AppLogger.sinks = originalSinks);

  test('forwards level, tag, message and error to every sink', () {
    final first = _RecordingSink();
    final second = _RecordingSink();
    AppLogger.sinks = [first, second];
    final error = StateError('boom');
    final stackTrace = StackTrace.current;

    AppLogger.e('ble', 'connect failed', error: error, stackTrace: stackTrace);

    for (final sink in [first, second]) {
      expect(sink.records, hasLength(1));
      final record = sink.records.single;
      expect(record.level, LogLevel.error);
      expect(record.tag, 'ble');
      expect(record.message, 'connect failed');
      expect(record.error, same(error));
      expect(record.stackTrace, same(stackTrace));
    }
  });

  test('a throwing sink does not stop the remaining sinks', () {
    final recording = _RecordingSink();
    AppLogger.sinks = [_ThrowingSink(), recording];

    AppLogger.w('mqtt', 'subscribe failed');

    expect(recording.records.single.level, LogLevel.warning);
  });
}

typedef _Record = ({
  LogLevel level,
  String tag,
  String message,
  Object? error,
  StackTrace? stackTrace,
});

final class _RecordingSink implements LogSink {
  final records = <_Record>[];

  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => records.add((
    level: level,
    tag: tag,
    message: message,
    error: error,
    stackTrace: stackTrace,
  ));
}

final class _ThrowingSink implements LogSink {
  @override
  void log(
    LogLevel level,
    String tag,
    String message, {
    Object? error,
    StackTrace? stackTrace,
  }) => throw StateError('sink failure');
}
