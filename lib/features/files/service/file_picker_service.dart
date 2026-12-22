import 'package:file_selector/file_selector.dart' as file_selector;

/// System dialogs for picking files; replaced by a fake in tests.
abstract interface class FilePickerService {
  Future<List<String>> pickFiles();

  Future<String?> pickFolder();
}

final class SystemFilePickerService implements FilePickerService {
  const SystemFilePickerService();

  @override
  Future<List<String>> pickFiles() async {
    final files = await file_selector.openFiles();
    return [for (final file in files) file.path];
  }

  @override
  Future<String?> pickFolder() => file_selector.getDirectoryPath();
}
