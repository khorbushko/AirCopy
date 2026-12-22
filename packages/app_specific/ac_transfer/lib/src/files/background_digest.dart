import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'digest_sink.dart';

/// SHA-256 on another isolate. In Dart it is slower than a good Wi-Fi link and
/// would otherwise limit the transfer and stall the interface.
final class BackgroundDigest {
  BackgroundDigest._(this._isolate, this._replies, this._input);

  static const _maxPending = 4;

  final Isolate _isolate;
  final StreamIterator<Object?> _replies;
  final SendPort _input;

  int _pending = 0;

  static Future<BackgroundDigest> start() async {
    final port = ReceivePort();
    final isolate = await Isolate.spawn(_run, port.sendPort);
    final replies = StreamIterator<Object?>(port);
    await replies.moveNext();
    return BackgroundDigest._(isolate, replies, replies.current! as SendPort);
  }

  /// Waits only while too many blocks are queued.
  Future<void> add(Uint8List block) async {
    _input.send(TransferableTypedData.fromList([block]));
    _pending++;
    if (_pending > _maxPending) {
      await _replies.moveNext();
      _pending--;
    }
  }

  /// Returns `null` if [dispose] was called meanwhile.
  Future<String?> close() async {
    _input.send(null);
    for (; _pending > 0; _pending--) {
      await _replies.moveNext();
    }
    final digest = await _replies.moveNext()
        ? _replies.current as String?
        : null;
    dispose();
    return digest;
  }

  void dispose() {
    _isolate.kill(priority: Isolate.immediate);
    unawaited(_replies.cancel());
  }

  static void _run(SendPort output) {
    final input = ReceivePort();
    final digest = DigestSink();
    output.send(input.sendPort);
    input.listen((message) {
      if (message is TransferableTypedData) {
        digest.add(message.materialize().asUint8List());
        output.send(true);
      } else {
        output.send(digest.close().toString());
        input.close();
      }
    });
  }
}
