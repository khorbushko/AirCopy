import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:ac_dto/ac_dto.dart';

import 'files/file_store.dart';
import 'pairing/device_identity.dart';
import 'pairing/pairing_code.dart';
import 'protocol.dart';
import 'session/incoming_session.dart';
import 'transfer_timeouts.dart';

/// Accepts one transfer at a time.
final class TransferServer {
  TransferServer({
    required DeviceIdentity identity,
    required FileStore store,
    required TransferTimeouts timeouts,
  }) : _identity = identity,
       _store = store,
       _timeouts = timeouts;

  final DeviceIdentity _identity;
  final FileStore _store;
  final TransferTimeouts _timeouts;
  final _incoming = StreamController<IncomingTransfer>.broadcast();

  HttpServer? _server;
  IncomingSession? _session;

  Stream<IncomingTransfer> get incoming => _incoming.stream;

  Future<int> start({int preferredPort = defaultTransferPort}) async {
    final running = _server;
    if (running != null) {
      return running.port;
    }
    final server = _server = await _bind(preferredPort);
    server.listen(
      (request) => unawaited(_handle(request)),
      // Failed TLS handshakes surface here, e.g. from a port scanner.
      onError: (Object _) {},
    );
    return server.port;
  }

  Future<void> close() async {
    _session?.cancel();
    await _server?.close(force: true);
    _server = null;
    await _incoming.close();
  }

  Future<HttpServer> _bind(int preferredPort) async {
    final context = _identity.serverContext();
    try {
      return await HttpServer.bindSecure(
        InternetAddress.anyIPv4,
        preferredPort,
        context,
      );
    } on SocketException {
      return HttpServer.bindSecure(InternetAddress.anyIPv4, 0, context);
    }
  }

  Future<void> _handle(HttpRequest request) async {
    try {
      final reply = await _route(request);
      await _respond(request, HttpStatus.ok, reply);
    } on ProtocolException catch (error) {
      await _respond(request, error.status, {'error': error.message});
    } on IOException {
      await _respond(request, HttpStatus.internalServerError, const {});
    }
  }

  Future<Map<String, Object?>> _route(HttpRequest request) async {
    final path = request.uri.pathSegments;
    if (path.length < 2 ||
        path[0] != Protocol.root ||
        path[1] != Protocol.transfers) {
      throw _notFound;
    }
    if (path.length == 2 && request.method == 'POST') {
      return _hello(HelloRequest.fromJson(await readJson(request)));
    }
    final session = _session;
    if (path.length < 3 || session == null || session.id != path[2]) {
      throw _notFound;
    }
    final token = request.headers.value(HttpHeaders.authorizationHeader);
    switch ((request.method, path.sublist(3))) {
      case ('GET', []):
        return {'status': session.status.name};
      case ('POST', ['cancel']):
        session.cancelledBySender();
        return const {};
      case ('POST', ['reveal']):
        return _reveal(session, await readJson(request));
      case ('PUT', ['files', final index]):
        await session.receiveFile(
          index: _parseIndex(index),
          token: token,
          contentLength: request.contentLength,
          content: request,
        );
        return const {};
      case ('POST', ['files', final index, 'commit']):
        final body = await readJson(request);
        await session.commitFile(
          index: _parseIndex(index),
          token: token,
          sha256: readName(body, 'sha256'),
        );
        return const {};
      default:
        throw _notFound;
    }
  }

  Map<String, Object?> _hello(HelloRequest hello) {
    if (_session case final current? when !current.isClosed) {
      throw const ProtocolException('Busy', HttpStatus.conflict);
    }
    final session = _session = IncomingSession(
      id: base64UrlEncode(PairingCode.createNonce()),
      hello: hello,
      receiverFingerprint: _identity.fingerprint,
      store: _store,
      timeouts: _timeouts,
    );
    return {'id': session.id, 'nonce': base64Encode(session.nonce)};
  }

  Future<Map<String, Object?>> _reveal(
    IncomingSession session,
    Map<String, Object?> body,
  ) async {
    session.reveal(readBytes(body, 'nonce'));
    _incoming.add(session);
    final token = await session.waitForToken();
    if (token == null) {
      throw const ProtocolException('Not accepted', HttpStatus.forbidden);
    }
    return {'token': token};
  }

  Future<void> _respond(
    HttpRequest request,
    int status,
    Map<String, Object?> body,
  ) async {
    final response = request.response;
    try {
      response
        ..statusCode = status
        ..headers.contentType = ContentType.json;
      if (status != HttpStatus.ok) {
        response.persistentConnection = false;
      }
      response.write(jsonEncode(body));
      await response.close();
    } on Exception {
      // The sender is gone; its session ends through its own timeout.
      return;
    }
  }

  static int _parseIndex(String value) =>
      int.tryParse(value) ?? (throw _notFound);

  static const _notFound = ProtocolException('Not found', HttpStatus.notFound);
}
