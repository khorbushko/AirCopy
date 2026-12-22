import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ac_dto/ac_dto.dart';

import '../files/file_store.dart';
import '../pairing/pairing_code.dart';
import '../protocol.dart';
import '../transfer_timeouts.dart';
import 'activity_watchdog.dart';
import 'transfer_reporter.dart';

/// Receiver side of one transfer.
final class IncomingSession implements IncomingTransfer {
  IncomingSession({
    required this.id,
    required HelloRequest hello,
    required Uint8List receiverFingerprint,
    required FileStore store,
    required TransferTimeouts timeouts,
  }) : offer = hello.offer,
       _commitment = hello.commitment,
       _receiverFingerprint = receiverFingerprint,
       _store = store,
       _timeouts = timeouts,
       _reporter = TransferReporter(hello.offer.files) {
    _timer = Timer(
      timeouts.reveal,
      () =>
          _close(SessionStatus.connectionLost, TransferFailure.connectionLost),
    );
  }

  final String id;
  @override
  final TransferOffer offer;

  final Uint8List nonce = PairingCode.createNonce();
  final Uint8List _commitment;
  final Uint8List _receiverFingerprint;
  final FileStore _store;
  final TransferTimeouts _timeouts;
  final TransferReporter _reporter;
  final _decision = Completer<bool>();
  final _savedPaths = <String>[];
  final String _token = base64UrlEncode(PairingCode.createNonce());

  Timer? _timer;
  ActivityWatchdog? _watchdog;
  StreamController<List<int>>? _upload;
  PartialFile? _uncommitted;
  String? _code;
  SessionStatus _status = SessionStatus.active;
  int _nextFile = 0;

  SessionStatus get status => _status;
  bool get isClosed => _status != SessionStatus.active;

  @override
  String get code => _code!;

  @override
  Stream<TransferEvent> get events => _reporter.events;

  /// Checks the sender's nonce; the transfer may be shown to the user after.
  void reveal(Uint8List senderNonce) {
    if (isClosed || _code != null) {
      throw const ProtocolException('Already revealed', HttpStatus.conflict);
    }
    if (!PairingCode.matches(nonce: senderNonce, commitment: _commitment)) {
      _close(SessionStatus.corrupted, TransferFailure.corrupted);
      throw const ProtocolException('Nonce mismatch', HttpStatus.forbidden);
    }
    final code = PairingCode.derive(
      receiverFingerprint: _receiverFingerprint,
      senderNonce: senderNonce,
      receiverNonce: nonce,
    );
    _code = code;
    _startApprovalTimer();
    _reporter.awaitingApproval(code);
  }

  /// The upload token, or `null` when the transfer was not accepted.
  Future<String?> waitForToken() async =>
      await _decision.future ? _token : null;

  @override
  void accept() {
    if (isClosed || _code == null || _decision.isCompleted) {
      return;
    }
    _startApprovalTimer();
    _decision.complete(true);
  }

  void _startApprovalTimer() {
    _timer?.cancel();
    _timer = Timer(
      _timeouts.approval,
      () => _close(SessionStatus.noAnswer, TransferFailure.noAnswer),
    );
  }

  void _startWatchdog() {
    _timer?.cancel();
    _watchdog ??= ActivityWatchdog(
      limit: _timeouts.idle,
      onExpired: () =>
          _close(SessionStatus.connectionLost, TransferFailure.connectionLost),
    );
  }

  @override
  void decline() => _close(SessionStatus.declined, TransferFailure.declined);

  @override
  void cancel() =>
      _close(SessionStatus.cancelledByReceiver, TransferFailure.cancelledHere);

  void cancelledBySender() =>
      _close(SessionStatus.cancelledBySender, TransferFailure.cancelledByPeer);

  Future<void> receiveFile({
    required int index,
    required String? token,
    required int contentLength,
    required Stream<List<int>> content,
  }) async {
    _authorize(token);
    if (index != _nextFile || _uncommitted != null || _upload != null) {
      throw const ProtocolException('Unexpected file', HttpStatus.conflict);
    }
    if (contentLength != offer.files[index].size) {
      throw const ProtocolException('Unexpected size');
    }
    _startWatchdog();
    final upload = _upload = _interruptible(content);
    PartialFile? file;
    try {
      file = await _store.create(offer.files[index].name);
      _reporter.startFile(index);
      await for (final chunk in upload.stream) {
        _watchdog?.touch();
        await file.add(chunk);
        _reporter.addBytes(index, chunk.length);
      }
      if (isClosed) {
        throw _gone;
      }
      if (file.length != contentLength) {
        throw const ProtocolException('Incomplete file');
      }
      _uncommitted = file;
    } on FileSystemException {
      _close(SessionStatus.cannotSave, TransferFailure.cannotSave);
      throw const ProtocolException(
        'Cannot save',
        HttpStatus.insufficientStorage,
      );
    } finally {
      _upload = null;
      if (_uncommitted == null) {
        unawaited(file?.discard());
      }
    }
  }

  Future<void> commitFile({
    required int index,
    required String? token,
    required String sha256,
  }) async {
    _authorize(token);
    final file = _uncommitted;
    if (index != _nextFile || file == null) {
      throw const ProtocolException('Nothing to commit', HttpStatus.conflict);
    }
    _watchdog?.touch();
    try {
      final digest = await file.finish();
      if (isClosed) {
        unawaited(file.discard());
        throw _gone;
      }
      if (digest != sha256) {
        _close(SessionStatus.corrupted, TransferFailure.corrupted);
        throw const ProtocolException(
          'Checksum mismatch',
          HttpStatus.unprocessableEntity,
        );
      }
      _uncommitted = null;
      _savedPaths.add(await file.publish());
    } on FileSystemException {
      unawaited(file.discard());
      _close(SessionStatus.cannotSave, TransferFailure.cannotSave);
      throw const ProtocolException(
        'Cannot save',
        HttpStatus.insufficientStorage,
      );
    }
    _nextFile++;
    if (_nextFile == offer.files.length) {
      _complete();
    }
  }

  void _authorize(String? token) {
    if (isClosed) {
      throw _gone;
    }
    if (!_decision.isCompleted || token != _token) {
      throw const ProtocolException('Not authorised', HttpStatus.unauthorized);
    }
  }

  /// Relays [content] until the session closes, so that a cancelled or stalled
  /// upload does not wait for data that never comes.
  StreamController<List<int>> _interruptible(Stream<List<int>> content) {
    late final StreamSubscription<List<int>> source;
    final relay = StreamController<List<int>>(
      onPause: () => source.pause(),
      onResume: () => source.resume(),
      onCancel: () => source.cancel(),
    );
    source = content.listen(
      (chunk) {
        if (!relay.isClosed) {
          relay.add(chunk);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (!relay.isClosed) {
          relay.addError(error, stackTrace);
        }
      },
      onDone: () => unawaited(relay.close()),
    );
    source.pause();
    relay.onListen = source.resume;
    return relay;
  }

  void _complete() {
    if (isClosed) {
      return;
    }
    _status = SessionStatus.completed;
    _watchdog?.stop();
    _reporter.complete(savedPaths: List.unmodifiable(_savedPaths));
  }

  void _close(SessionStatus status, TransferFailure failure) {
    if (isClosed) {
      return;
    }
    _status = status;
    _timer?.cancel();
    _watchdog?.stop();
    if (!_decision.isCompleted) {
      _decision.complete(false);
    }
    final upload = _upload;
    if (upload != null && !upload.isClosed) {
      upload.addError(_gone);
      unawaited(upload.close());
    }
    unawaited(_uncommitted?.discard());
    _uncommitted = null;
    _reporter.fail(failure);
  }

  static const _gone = ProtocolException('Transfer is over', HttpStatus.gone);
}
