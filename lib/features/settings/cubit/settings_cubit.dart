import 'package:ac_storage/ac_storage.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:aircopy/features/files/service/file_picker_service.dart';
import 'package:aircopy/features/settings/cubit/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required ACAppSettingsRepository settingsRepository,
    required SaveFolder saveFolder,
    required FilePickerService filePicker,
  }) : _settingsRepository = settingsRepository,
       _saveFolder = saveFolder,
       _filePicker = filePicker,
       super(const SettingsState());

  static const _tag = 'settings';

  final ACAppSettingsRepository _settingsRepository;
  final SaveFolder _saveFolder;
  final FilePickerService _filePicker;

  Future<void> load() async {
    final loaded = SettingsState(
      loaded: true,
      language: await _settingsRepository.currentLanguage,
      theme: await _settingsRepository.interfaceTheme,
      deviceName: await _settingsRepository.deviceName,
      saveFolder: await _saveFolder.path(),
      appVersion: await _settingsRepository.appVersion(),
    );
    if (!isClosed) {
      emit(loaded);
    }
  }

  Future<void> selectLanguage(AppLanguageCode language) async {
    emit(state.copyWith(language: language));
    await _settingsRepository.updateSelectedLanguage(language);
  }

  Future<void> selectTheme(InterfaceTheme theme) async {
    emit(state.copyWith(theme: theme));
    await _settingsRepository.updateInterfaceThemeSelection(theme);
  }

  /// An empty [name] restores the computer's own name.
  Future<void> rename(String name) async {
    await _settingsRepository.updateDeviceName(name.trim());
    final deviceName = await _settingsRepository.deviceName;
    if (!isClosed) {
      emit(state.copyWith(deviceName: deviceName));
    }
  }

  Future<void> pickSaveFolder() async {
    final path = await _filePicker.pickFolder();
    if (path == null) {
      return;
    }
    try {
      await _saveFolder.choose(path);
    } on Exception catch (error) {
      AppLogger.w(_tag, 'Cannot use the picked folder', error: error);
      if (!isClosed) {
        emit(state.copyWith(saveFolderFailures: state.saveFolderFailures + 1));
      }
      return;
    }
    await _showSaveFolder();
  }

  Future<void> resetSaveFolder() async {
    await _saveFolder.reset();
    await _showSaveFolder();
  }

  Future<void> _showSaveFolder() async {
    final path = await _saveFolder.path();
    if (!isClosed) {
      emit(state.copyWith(saveFolder: path));
    }
  }
}
