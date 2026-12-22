import 'package:ac_storage/ac_storage.dart';
import 'package:aircopy/features/files/service/file_picker_service.dart';

final class FakeFilePicker implements FilePickerService {
  List<String> files = const [];
  String? folder;
  int filePicks = 0;

  @override
  Future<List<String>> pickFiles() async {
    filePicks++;
    return files;
  }

  @override
  Future<String?> pickFolder() async => folder;
}

final class FakeSystemFolders implements SystemFolders {
  bool refusesGrants = false;
  final revealed = <String>[];

  @override
  Future<String> defaultSaveFolder() async => '/downloads';

  @override
  Future<String> createGrant(String path) async {
    if (refusesGrants) {
      throw Exception('refused');
    }
    return path;
  }

  @override
  Future<String?> openGrant(String grant) async => grant;

  @override
  Future<void> reveal(String path) async => revealed.add(path);
}
