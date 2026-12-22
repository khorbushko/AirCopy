import 'dart:async';

import 'package:ac_dto/ac_dto.dart';
import 'package:aircopy/features/transfer/cubit/send_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SendCubit extends Cubit<SendState> {
  SendCubit({required FileTransferService transferService})
    : _transferService = transferService,
      super(const SendState());

  final FileTransferService _transferService;

  OutgoingTransfer? _transfer;
  StreamSubscription<TransferEvent>? _events;

  void send({
    required LocalDevice self,
    required NearbyDevice to,
    required List<LocalFile> files,
  }) {
    if (_transfer != null || files.isEmpty) {
      return;
    }
    emit(SendState(step: SendStep.connecting, deviceName: to.name));
    final transfer = _transfer = _transferService.send(
      self: self,
      to: to,
      files: files,
    );
    _events = transfer.events.listen(_onEvent);
  }

  void confirmCode() {
    if (state.step == SendStep.comparingCodes) {
      _transfer?.confirmCode();
      emit(state.copyWith(step: SendStep.awaitingApproval));
    }
  }

  void cancel() => _transfer?.cancel();

  /// Closes the result.
  void dismiss() {
    if (_transfer == null) {
      emit(const SendState());
    }
  }

  @override
  Future<void> close() async {
    _transfer?.cancel();
    await _events?.cancel();
    return super.close();
  }

  void _onEvent(TransferEvent event) {
    switch (event) {
      case TransferAwaitingApproval(:final code):
        emit(state.copyWith(step: SendStep.comparingCodes, code: code));
      case TransferRunning(:final progress):
        emit(state.copyWith(step: SendStep.running, progress: progress));
      case TransferCompleted():
        _transfer = null;
        emit(state.copyWith(step: SendStep.completed));
      case TransferFailed(failure: TransferFailure.cancelledHere):
        _transfer = null;
        emit(const SendState());
      case TransferFailed(:final failure):
        _transfer = null;
        emit(state.copyWith(step: SendStep.failed, failure: failure));
    }
  }
}
