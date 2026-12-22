import 'local_device.dart';
import 'nearby_device.dart';
import 'transfer_event.dart';
import 'transfer_file.dart';
import 'transfer_offer.dart';

/// Port tried first when receiving, so that an address typed by hand usually
/// works without one.
const defaultTransferPort = 47821;

abstract interface class FileTransferService {
  /// Transfers other devices want to make to this one.
  Stream<IncomingTransfer> get incoming;

  /// Starts accepting connections and returns the port in use.
  Future<int> startReceiving();

  OutgoingTransfer send({
    required LocalDevice self,
    required NearbyDevice to,
    required List<LocalFile> files,
  });

  Future<void> dispose();
}

abstract interface class OutgoingTransfer {
  /// Single-subscription; ends after [TransferCompleted] or [TransferFailed].
  Stream<TransferEvent> get events;

  /// The user saw the same code on both screens. No file content leaves this
  /// device before.
  void confirmCode();

  void cancel();
}

abstract interface class IncomingTransfer {
  TransferOffer get offer;
  String get code;

  /// Single-subscription; ends after [TransferCompleted] or [TransferFailed].
  Stream<TransferEvent> get events;

  void accept();
  void decline();
  void cancel();
}
