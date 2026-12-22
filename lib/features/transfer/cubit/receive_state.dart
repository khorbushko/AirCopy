import 'package:ac_dto/ac_dto.dart';
import 'package:equatable/equatable.dart';

enum ReceiveStep { idle, requested, awaitingSender, running, completed, failed }

final class ReceiveState extends Equatable {
  const ReceiveState({
    this.step = ReceiveStep.idle,
    this.offer,
    this.code,
    this.progress,
    this.savedPaths = const [],
    this.failure,
  });

  final ReceiveStep step;
  final TransferOffer? offer;
  final String? code;
  final TransferProgress? progress;
  final List<String> savedPaths;
  final TransferFailure? failure;

  ReceiveState copyWith({
    ReceiveStep? step,
    TransferProgress? progress,
    List<String>? savedPaths,
    TransferFailure? failure,
  }) {
    return ReceiveState(
      step: step ?? this.step,
      offer: offer,
      code: code,
      progress: progress ?? this.progress,
      savedPaths: savedPaths ?? this.savedPaths,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [step, offer, code, progress, savedPaths, failure];
}
