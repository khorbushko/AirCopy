import 'dart:io';

import 'package:ac_dto/ac_dto.dart';
import 'package:aircopy/features/files/cubit/files_state.dart';
import 'package:aircopy/features/files/service/file_picker_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Files picked for sending.
class FilesCubit extends Cubit<FilesState> {
  FilesCubit({required FilePickerService filePicker})
    : _filePicker = filePicker,
      super(const FilesState());

  final FilePickerService _filePicker;

  Future<void> pick() async => add(await _filePicker.pickFiles());

  Future<void> add(List<String> paths) async {
    final added = <LocalFile>[];
    var folders = 0;
    for (final path in paths) {
      final stat = await FileStat.stat(path);
      if (stat.type == FileSystemEntityType.directory) {
        folders++;
      } else if (stat.type == FileSystemEntityType.file) {
        added.add(
          LocalFile(
            path: path,
            name: path.split(Platform.pathSeparator).last,
            size: stat.size,
          ),
        );
      }
    }
    if (isClosed) {
      return;
    }
    // A file added again replaces its older entry, whose size may be outdated.
    final byPath = {
      for (final file in [...state.files, ...added]) file.path: file,
    };
    emit(
      state.copyWith(
        files: List.unmodifiable(byPath.values),
        skippedFolders: state.skippedFolders + folders,
      ),
    );
  }

  void remove(LocalFile file) => emit(
    state.copyWith(
      files: [
        for (final other in state.files)
          if (other.path != file.path) other,
      ],
    ),
  );

  void clear() => emit(state.copyWith(files: const []));
}
