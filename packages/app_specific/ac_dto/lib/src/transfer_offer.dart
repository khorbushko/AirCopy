import 'package:equatable/equatable.dart';

import 'device_platform.dart';
import 'transfer_file.dart';

final class TransferOffer extends Equatable {
  const TransferOffer({
    required this.senderName,
    required this.senderPlatform,
    required this.files,
  });

  final String senderName;
  final DevicePlatform senderPlatform;
  final List<OfferedFile> files;

  int get totalSize => files.fold(0, (sum, file) => sum + file.size);

  @override
  List<Object?> get props => [senderName, senderPlatform, files];
}
