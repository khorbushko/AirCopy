import 'dart:async';

import 'package:ac_dto/ac_dto.dart';
import 'package:ac_storage/ac_storage.dart';
import 'package:aircopy/features/transfer/cubit/receive_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceiveCubit extends Cubit<ReceiveState> {
  ReceiveCubit({
    required FileTransferService transferService,
    required SaveFolder saveFolder,
  }) : _saveFolder = saveFolder,
       super(const ReceiveState()) {
    _incoming = transferService.incoming.listen(_onIncoming);
  }

  final SaveFolder _saveFolder;
  late final StreamSubscription<IncomingTransfer> _incoming;

  IncomingTransfer? _transfer;
  StreamSubscription<TransferEvent>? _events;

  void accept() {
    if (state.step == ReceiveStep.requested) {
      _transfer?.accept();
      emit(state.copyWith(step: ReceiveStep.awaitingSender));
    }
  }

  void decline() => _transfer?.decline();

  void cancel() => _transfer?.cancel();

  /// Closes the result.
  void dismiss() {
    if (_transfer == null) {
      emit(const ReceiveState());
    }
  }

  Future<void> revealSavedFiles() async {
    if (state.savedPaths case [final first, ...]) {
      await _saveFolder.reveal(first);
    }
  }

  @override
  Future<void> close() async {
    await _incoming.cancel();
    await _events?.cancel();
    return super.close();
  }

  void _onIncoming(IncomingTransfer transfer) {
    unawaited(_events?.cancel());
    _transfer = transfer;
    emit(
      ReceiveState(
        step: ReceiveStep.requested,
        offer: transfer.offer,
        code: transfer.code,
      ),
    );
    _events = transfer.events.listen(_onEvent);
  }

  void _onEvent(TransferEvent event) {
    switch (event) {
      case TransferAwaitingApproval():
        break;
      case TransferRunning(:final progress):
        emit(state.copyWith(step: ReceiveStep.running, progress: progress));
      case TransferCompleted(:final savedPaths):
        _transfer = null;
        emit(
          state.copyWith(step: ReceiveStep.completed, savedPaths: savedPaths),
        );
      case TransferFailed(
        failure: TransferFailure.cancelledHere || TransferFailure.declined,
      ):
        _transfer = null;
        emit(const ReceiveState());
      case TransferFailed(:final failure):
        _transfer = null;
        emit(state.copyWith(step: ReceiveStep.failed, failure: failure));
    }
  }
}
