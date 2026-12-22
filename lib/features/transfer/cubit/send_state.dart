import 'package:ac_dto/ac_dto.dart';
import 'package:equatable/equatable.dart';

enum SendStep {
  idle,
  connecting,
  comparingCodes,
  awaitingApproval,
  running,
  completed,
  failed,
}

final class SendState extends Equatable {
  const SendState({
    this.step = SendStep.idle,
    this.deviceName = '',
    this.code,
    this.progress,
    this.failure,
  });

  final SendStep step;
  final String deviceName;
  final String? code;
  final TransferProgress? progress;
  final TransferFailure? failure;

  SendState copyWith({
    SendStep? step,
    String? code,
    TransferProgress? progress,
    TransferFailure? failure,
  }) {
    return SendState(
      step: step ?? this.step,
      deviceName: deviceName,
      code: code ?? this.code,
      progress: progress ?? this.progress,
      failure: failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [step, deviceName, code, progress, failure];
}
