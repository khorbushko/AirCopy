import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:ac_dto/ac_dto.dart';

import '../files/background_digest.dart';
import '../pairing/certificate_pin.dart';
import '../pairing/pairing_code.dart';
import '../protocol.dart';
import '../reachable_host.dart';
import '../transfer_timeouts.dart';
import 'activity_watchdog.dart';
import 'transfer_reporter.dart';

/// Sender side of one transfer.
final class OutgoingSession implements OutgoingTransfer {
  OutgoingSession({
    required LocalDevice self,
    required NearbyDevice target,
    required List<LocalFile> files,
    required TransferTimeouts timeouts,
  }) : _target = target,
       _files = files,
       _timeouts = timeouts,
       _offer = TransferOffer(
         senderName: self.name,
         senderPlatform: self.platform,
         files: [
           for (final file in files)
             OfferedFile(name: file.name, size: file.size),
         ],
       ) {
    _reporter = TransferReporter(_offer.files);
    _client = _createClient();
  }

  static const _blockSize = 1 << 18;

  final NearbyDevice _target;
  final List<LocalFile> _files;
  final TransferTimeouts _timeouts;
  final TransferOffer _offer;
  final _pin = CertificatePin();
  final _stopped = Completer<void>();
  final _codeConfirmed = Completer<void>();

  late final TransferReporter _reporter;
  late final HttpClient _client;

  ActivityWatchdog? _watchdog;
  Uri? _base;
  String? _sessionId;
  String? _token;

  @override
  Stream<TransferEvent> get events => _reporter.events;

  /// Never throws; the outcome is the last of [events].
  Future<void> run() async {
    try {
      await Future.any([_transfer(), _stopped.future]);
      _reporter.complete();
    } on _Stopped catch (stop) {
      if (stop.tellReceiver) {
        unawaited(_tellReceiver());
      }
      _reporter.fail(stop.failure);
    } on FileSystemException {
      unawaited(_tellReceiver());
      _reporter.fail(TransferFailure.fileUnreadable);
    } on Exception {
      _reporter.fail(await _explainLostConnection());
    } finally {
      _watchdog?.stop();
      _client.close(force: true);
    }
  }

  @override
  void confirmCode() {
    if (!_codeConfirmed.isCompleted) {
      _codeConfirmed.complete();
    }
  }

  @override
  void cancel() =>
      _stop(const _Stopped(TransferFailure.cancelledHere, tellReceiver: true));

  Future<void> _transfer() async {
    final host = await findReachableHost(
      _target.hosts,
      _target.port,
      timeout: _timeouts.connect,
    );
    if (host == null) {
      throw const _Stopped(TransferFailure.unreachable);
    }
    _base = Uri(scheme: 'https', host: host, port: _target.port);
    await _pair();
    await _codeConfirmed.future.timeout(
      _timeouts.approval,
      onTimeout: () =>
          throw const _Stopped(TransferFailure.noAnswer, tellReceiver: true),
    );
    _watchdog = ActivityWatchdog(
      limit: _timeouts.idle,
      onExpired: () => _stop(const _Stopped(TransferFailure.connectionLost)),
    );
    for (var index = 0; index < _files.length; index++) {
      await _sendFile(index);
    }
  }

  Future<void> _pair() async {
    final nonce = PairingCode.createNonce();
    final hello = await _post(
      '/${Protocol.root}/${Protocol.transfers}',
      HelloRequest(
        offer: _offer,
        commitment: PairingCode.commitmentFor(nonce),
      ).toJson(),
    ).timeout(_timeouts.connect);
    final id = _sessionId = readName(hello, 'id');
    final code = PairingCode.derive(
      receiverFingerprint: _pin.fingerprint!,
      senderNonce: nonce,
      receiverNonce: _readNonce(hello),
    );
    _reporter.awaitingApproval(code);

    final approval = await _post('${Protocol.transferPath(id)}/reveal', {
      'nonce': base64Encode(nonce),
    }).timeout(_timeouts.approval + _timeouts.connect);
    _token = readName(approval, 'token');
  }

  Uint8List _readNonce(Map<String, Object?> hello) {
    final nonce = readBytes(hello, 'nonce');
    if (nonce.length != PairingCode.nonceLength) {
      throw const ProtocolException('Invalid nonce');
    }
    return nonce;
  }

  Future<void> _sendFile(int index) async {
    final file = _files[index];
    final path = '${Protocol.transferPath(_sessionId!)}/files/$index';
    final source = await File(file.path).open();
    final digest = await BackgroundDigest.start();
    try {
      if (await source.length() != file.size) {
        throw const _Stopped(
          TransferFailure.fileUnreadable,
          tellReceiver: true,
        );
      }
      _reporter.startFile(index);
      final request = await _open('PUT', path);
      request.contentLength = file.size;
      await request.addStream(_read(source, index, digest));
      await _readReply(await request.close());
      _watchdog?.touch();
      await _post('$path/commit', {'sha256': await digest.close()});
      _watchdog?.touch();
    } finally {
      digest.dispose();
      await source.close();
    }
  }

  /// Reads no more than offered, so a file that grows meanwhile still fits.
  Stream<List<int>> _read(
    RandomAccessFile source,
    int index,
    BackgroundDigest digest,
  ) async* {
    var remaining = _files[index].size;
    while (remaining > 0) {
      final block = await source.read(min(remaining, _blockSize));
      if (block.isEmpty) {
        throw const _Stopped(
          TransferFailure.fileUnreadable,
          tellReceiver: true,
        );
      }
      remaining -= block.length;
      await digest.add(block);
      yield block;
      _watchdog?.touch();
      _reporter.addBytes(index, block.length);
    }
  }

  Future<Map<String, Object?>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final request = await _open('POST', path);
    request.headers.contentType = ContentType.json;
    request.add(utf8.encode(jsonEncode(body)));
    return _readReply(await request.close());
  }

  Future<HttpClientRequest> _open(
    String method,
    String path, [
    HttpClient? client,
  ]) async {
    final request = await (client ?? _client).openUrl(
      method,
      _base!.replace(path: path),
    );
    if (_token case final token?) {
      request.headers.set(HttpHeaders.authorizationHeader, token);
    }
    return request;
  }

  Future<Map<String, Object?>> _readReply(HttpClientResponse response) async {
    if (response.statusCode == HttpStatus.ok) {
      return readJson(response);
    }
    await response.drain<void>();
    switch (response.statusCode) {
      case HttpStatus.conflict when _sessionId == null:
        throw const _Stopped(TransferFailure.busy);
      case HttpStatus.upgradeRequired || HttpStatus.notFound
          when _sessionId == null:
        throw const _Stopped(TransferFailure.incompatible);
      default:
        throw ProtocolException('Rejected', response.statusCode);
    }
  }

  /// A closed connection looks the same whether the receiver declined,
  /// cancelled or left the network, so ask.
  Future<TransferFailure> _explainLostConnection() async {
    if (_sessionId == null) {
      return _pin.fingerprint == null
          ? TransferFailure.unreachable
          : TransferFailure.incompatible;
    }
    final status = await _withFreshClient('GET', '');
    return switch (SessionStatus.fromName(status?['status'])) {
      SessionStatus.declined => TransferFailure.declined,
      SessionStatus.noAnswer => TransferFailure.noAnswer,
      SessionStatus.cancelledByReceiver => TransferFailure.cancelledByPeer,
      SessionStatus.corrupted => TransferFailure.corrupted,
      SessionStatus.cannotSave => TransferFailure.cannotSave,
      _ => TransferFailure.connectionLost,
    };
  }

  Future<void> _tellReceiver() async {
    if (_sessionId != null) {
      await _withFreshClient('POST', '/cancel');
    }
  }

  Future<Map<String, Object?>?> _withFreshClient(
    String method,
    String action,
  ) async {
    final client = _createClient();
    try {
      final path = '${Protocol.transferPath(_sessionId!)}$action';
      return await () async {
        final request = await _open(method, path, client);
        return _readReply(await request.close());
      }().timeout(_timeouts.connect);
    } on Exception {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  void _stop(_Stopped reason) {
    if (!_stopped.isCompleted && !_reporter.isFinished) {
      _stopped.completeError(reason);
    }
  }

  HttpClient _createClient() =>
      HttpClient(context: SecurityContext(withTrustedRoots: false))
        ..connectionTimeout = _timeouts.connect
        ..findProxy = ((_) => 'DIRECT')
        ..badCertificateCallback = (certificate, _, _) =>
            _pin.accept(certificate.der);
}

final class _Stopped implements Exception {
  const _Stopped(this.failure, {this.tellReceiver = false});

  final TransferFailure failure;
  final bool tellReceiver;
}
