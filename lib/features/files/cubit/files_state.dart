import 'package:ac_dto/ac_dto.dart';
import 'package:equatable/equatable.dart';

final class FilesState extends Equatable {
  const FilesState({this.files = const [], this.skippedFolders = 0});

  final List<LocalFile> files;

  /// Grows whenever folders were left out, so the view can say so each time.
  final int skippedFolders;

  int get totalSize => files.fold(0, (sum, file) => sum + file.size);

  FilesState copyWith({List<LocalFile>? files, int? skippedFolders}) {
    return FilesState(
      files: files ?? this.files,
      skippedFolders: skippedFolders ?? this.skippedFolders,
    );
  }

  @override
  List<Object?> get props => [files, skippedFolders];
}
