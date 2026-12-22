import 'package:equatable/equatable.dart';

import 'transfer_progress.dart';

enum TransferFailure {
  unreachable,
  busy,
  declined,
  noAnswer,
  cancelledHere,
  cancelledByPeer,
  connectionLost,
  corrupted,
  fileUnreadable,
  cannotSave,
  incompatible,
}

sealed class TransferEvent extends Equatable {
  const TransferEvent();

  @override
  List<Object?> get props => [];
}

/// Both screens show [code]. The receiver has to accept and the sender has to
/// confirm the code, in any order.
final class TransferAwaitingApproval extends TransferEvent {
  const TransferAwaitingApproval(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class TransferRunning extends TransferEvent {
  const TransferRunning(this.progress);

  final TransferProgress progress;

  @override
  List<Object?> get props => [progress];
}

/// Last event of a successful transfer. [savedPaths] is empty on the sender.
final class TransferCompleted extends TransferEvent {
  const TransferCompleted({this.savedPaths = const []});

  final List<String> savedPaths;

  @override
  List<Object?> get props => [savedPaths];
}

/// Last event of an unsuccessful transfer.
final class TransferFailed extends TransferEvent {
  const TransferFailed(this.failure);

  final TransferFailure failure;

  @override
  List<Object?> get props => [failure];
}
