import 'package:equatable/equatable.dart';

final class TransferProgress extends Equatable {
  const TransferProgress({
    required this.fileName,
    required this.fileNumber,
    required this.fileCount,
    required this.transferredBytes,
    required this.totalBytes,
  });

  final String fileName;

  /// 1-based.
  final int fileNumber;
  final int fileCount;
  final int transferredBytes;
  final int totalBytes;

  double get fraction =>
      totalBytes == 0 ? 1 : (transferredBytes / totalBytes).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
    fileName,
    fileNumber,
    fileCount,
    transferredBytes,
    totalBytes,
  ];
}
