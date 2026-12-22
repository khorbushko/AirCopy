import 'package:ac_storage/src/platform/system_folders.dart';
import 'package:ac_storage/src/settings_repository.dart';

/// Where received files go: Downloads, or a folder the user picked.
final class SaveFolder {
  SaveFolder({
    required ACAppSettingsRepository settingsRepository,
    SystemFolders? systemFolders,
  }) : _settingsRepository = settingsRepository,
       _systemFolders = systemFolders ?? SystemFolders();

  final ACAppSettingsRepository _settingsRepository;
  final SystemFolders _systemFolders;

  String? _opened;

  /// Falls back to the default while the picked folder is unavailable, e.g. on
  /// an unplugged drive.
  Future<String> path() async {
    if (_opened case final opened?) {
      return opened;
    }
    final stored = await _settingsRepository.loadSaveFolder();
    if (stored != null) {
      final opened = await _systemFolders.openGrant(stored.grant);
      if (opened != null) {
        return _opened = opened;
      }
    }
    return _systemFolders.defaultSaveFolder();
  }

  Future<void> choose(String path) async {
    final grant = await _systemFolders.createGrant(path);
    await _settingsRepository.storeSaveFolder(path: path, grant: grant);
    _opened = null;
  }

  Future<void> reset() async {
    await _settingsRepository.clearSaveFolder();
    _opened = null;
  }

  Future<void> reveal(String filePath) => _systemFolders.reveal(filePath);
}
