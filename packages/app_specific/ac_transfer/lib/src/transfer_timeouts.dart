final class TransferTimeouts {
  const TransferTimeouts({
    this.connect = const Duration(seconds: 5),
    this.reveal = const Duration(seconds: 15),
    this.approval = const Duration(minutes: 2),
    this.idle = const Duration(seconds: 20),
  });

  final Duration connect;

  /// How long a sender may take between announcing itself and proving its
  /// nonce, while it blocks other senders.
  final Duration reveal;

  /// How long the receiver has to accept, and the sender to confirm the code.
  final Duration approval;

  /// How long a running transfer may go without moving any data.
  final Duration idle;
}
