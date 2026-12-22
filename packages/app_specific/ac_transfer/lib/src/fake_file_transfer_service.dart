import 'dart:async';

import 'package:ac_dto/ac_dto.dart';

final class FakeFileTransferService implements FileTransferService {
  FakeFileTransferService({this.port = defaultTransferPort});

  final int port;
  final sent = <FakeOutgoingTransfer>[];
  final _incoming = StreamController<IncomingTransfer>.broadcast(sync: true);

  Exception? startError;

  @override
  Stream<IncomingTransfer> get incoming => _incoming.stream;

  void receive(IncomingTransfer transfer) => _incoming.add(transfer);

  @override
  Future<int> startReceiving() async {
    if (startError case final error?) {
      throw error;
    }
    return port;
  }

  @override
  OutgoingTransfer send({
    required LocalDevice self,
    required NearbyDevice to,
    required List<LocalFile> files,
  }) {
    final transfer = FakeOutgoingTransfer(self: self, to: to, files: files);
    sent.add(transfer);
    return transfer;
  }

  @override
  Future<void> dispose() => _incoming.close();
}

final class FakeOutgoingTransfer implements OutgoingTransfer {
  FakeOutgoingTransfer({
    required this.self,
    required this.to,
    required this.files,
  });

  final LocalDevice self;
  final NearbyDevice to;
  final List<LocalFile> files;
  final controller = StreamController<TransferEvent>();

  bool codeConfirmed = false;
  bool cancelled = false;

  @override
  Stream<TransferEvent> get events => controller.stream;

  @override
  void confirmCode() => codeConfirmed = true;

  @override
  void cancel() {
    cancelled = true;
    controller.add(const TransferFailed(TransferFailure.cancelledHere));
  }
}

final class FakeIncomingTransfer implements IncomingTransfer {
  FakeIncomingTransfer({required this.offer, this.code = '123456'});

  @override
  final TransferOffer offer;
  @override
  final String code;
  final controller = StreamController<TransferEvent>();

  bool accepted = false;
  bool declined = false;
  bool cancelled = false;

  @override
  Stream<TransferEvent> get events => controller.stream;

  @override
  void accept() => accepted = true;

  @override
  void decline() {
    declined = true;
    controller.add(const TransferFailed(TransferFailure.declined));
  }

  @override
  void cancel() {
    cancelled = true;
    controller.add(const TransferFailed(TransferFailure.cancelledHere));
  }
}
