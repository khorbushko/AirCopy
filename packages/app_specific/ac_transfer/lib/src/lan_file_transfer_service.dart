import 'dart:async';

import 'package:ac_dto/ac_dto.dart';

import 'files/file_store.dart';
import 'pairing/device_identity.dart';
import 'session/outgoing_session.dart';
import 'transfer_server.dart';
import 'transfer_timeouts.dart';

final class LanFileTransferService implements FileTransferService {
  LanFileTransferService({
    required Future<String> Function() resolveSaveFolder,
    TransferTimeouts timeouts = const TransferTimeouts(),
  }) : _store = FileStore(resolveFolder: resolveSaveFolder),
       _timeouts = timeouts;

  final FileStore _store;
  final TransferTimeouts _timeouts;
  final _incoming = StreamController<IncomingTransfer>.broadcast();

  Future<TransferServer>? _server;

  @override
  Stream<IncomingTransfer> get incoming => _incoming.stream;

  @override
  Future<int> startReceiving() async {
    final server = await (_server ??= _createServer());
    return server.start();
  }

  @override
  OutgoingTransfer send({
    required LocalDevice self,
    required NearbyDevice to,
    required List<LocalFile> files,
  }) {
    final session = OutgoingSession(
      self: self,
      target: to,
      files: files,
      timeouts: _timeouts,
    );
    unawaited(session.run());
    return session;
  }

  @override
  Future<void> dispose() async {
    await (await _server)?.close();
    await _incoming.close();
  }

  Future<TransferServer> _createServer() async {
    final server = TransferServer(
      identity: await DeviceIdentity.generate(),
      store: _store,
      timeouts: _timeouts,
    );
    server.incoming.listen(_incoming.add);
    return server;
  }
}
