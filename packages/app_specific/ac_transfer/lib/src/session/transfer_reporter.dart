import 'dart:async';

import 'package:ac_dto/ac_dto.dart';

/// Event stream of one transfer. Ends with the first final event and limits
/// how often progress is reported.
final class TransferReporter {
  TransferReporter(this._files)
    : _totalBytes = _files.fold(0, (sum, file) => sum + file.size);

  static const _progressInterval = Duration(milliseconds: 100);

  final List<OfferedFile> _files;
  final int _totalBytes;
  final _events = StreamController<TransferEvent>();
  final _sinceProgress = Stopwatch();

  int _transferredBytes = 0;

  Stream<TransferEvent> get events => _events.stream;
  bool get isFinished => _events.isClosed;

  void awaitingApproval(String code) => _add(TransferAwaitingApproval(code));

  void startFile(int index) => _reportProgress(index);

  void addBytes(int index, int count) {
    _transferredBytes += count;
    if (_sinceProgress.elapsed >= _progressInterval) {
      _reportProgress(index);
    }
  }

  void complete({List<String> savedPaths = const []}) =>
      _finish(TransferCompleted(savedPaths: savedPaths));

  void fail(TransferFailure failure) => _finish(TransferFailed(failure));

  void _reportProgress(int index) {
    _sinceProgress
      ..reset()
      ..start();
    _add(
      TransferRunning(
        TransferProgress(
          fileName: _files[index].name,
          fileNumber: index + 1,
          fileCount: _files.length,
          transferredBytes: _transferredBytes,
          totalBytes: _totalBytes,
        ),
      ),
    );
  }

  void _add(TransferEvent event) {
    if (!isFinished) {
      _events.add(event);
    }
  }

  void _finish(TransferEvent event) {
    if (isFinished) {
      return;
    }
    _events.add(event);
    unawaited(_events.close());
  }
}
