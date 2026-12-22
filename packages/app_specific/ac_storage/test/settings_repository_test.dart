import 'package:ac_storage/ac_storage.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  ACAppSettingsRepository repository({
    String language = 'en',
    String hostName = 'Kyiv-Mac.local',
  }) => ACAppSettingsRepository(
    systemLanguageCode: () => language,
    hostName: () => hostName,
  );

  test('follows the system until something is chosen', () async {
    expect(await repository().interfaceTheme, InterfaceTheme.system);
    expect(InterfaceTheme.system.mode(), ThemeMode.system);
    expect(await repository().currentLanguage, AppLanguageCode.en);
    expect(
      await repository(language: 'uk').currentLanguage,
      AppLanguageCode.ua,
    );
    expect(
      await repository(language: 'fr').currentLanguage,
      AppLanguageCode.en,
    );
    expect(await repository().deviceName, 'Kyiv-Mac');
    expect(await repository(hostName: '').deviceName, 'airCopy');
  });

  test('chosen values survive a restart', () async {
    await repository().updateSelectedLanguage(AppLanguageCode.ua);
    await repository().updateInterfaceThemeSelection(InterfaceTheme.dark);
    await repository().updateDeviceName('Ноутбук');

    expect(await repository().currentLanguage, AppLanguageCode.ua);
    expect(await repository().interfaceTheme, InterfaceTheme.dark);
    expect(await repository().deviceName, 'Ноутбук');
  });

  test('an empty device name restores the default', () async {
    await repository().updateDeviceName('X');
    await repository().updateDeviceName('');
    expect(await repository().deviceName, 'Kyiv-Mac');
  });

  group('SaveFolder', () {
    late _FakeSystemFolders system;
    setUp(() => system = _FakeSystemFolders());

    SaveFolder saveFolder() =>
        SaveFolder(settingsRepository: repository(), systemFolders: system);

    test('is Downloads until a folder is picked, and after a reset', () async {
      final folder = saveFolder();
      expect(await folder.path(), '/downloads');
      await folder.choose('/picked');
      expect(await folder.path(), '/picked');
      await folder.reset();
      expect(await folder.path(), '/downloads');
    });

    test('remembers the picked folder after a restart', () async {
      await saveFolder().choose('/picked');
      expect(await saveFolder().path(), '/picked');
    });

    test('uses Downloads while the picked folder is unavailable', () async {
      await saveFolder().choose('/picked');
      system.available = false;
      expect(await saveFolder().path(), '/downloads');
      system.available = true;
      expect(await saveFolder().path(), '/picked');
    });
  });
}

final class _FakeSystemFolders implements SystemFolders {
  bool available = true;

  @override
  Future<String> defaultSaveFolder() async => '/downloads';

  @override
  Future<String> createGrant(String path) async => 'grant:$path';

  @override
  Future<String?> openGrant(String grant) async =>
      available ? grant.replaceFirst('grant:', '') : null;

  @override
  Future<void> reveal(String path) async {}
}
