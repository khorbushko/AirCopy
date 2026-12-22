import 'dart:convert';
import 'dart:io';

import 'package:ac_discovery/testing.dart';
import 'package:ac_storage/ac_storage.dart';
import 'package:ac_transfer/testing.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:aircopy/main/app/ac_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

void main() {
  const pc = NearbyDevice(
    id: 'pc',
    name: 'Office PC',
    platform: DevicePlatform.windows,
    hosts: ['192.168.1.9'],
    port: 47821,
  );

  late FakeDeviceDiscoveryService discovery;
  late FakeFileTransferService transfer;
  late FakeFilePicker picker;
  late FakeSystemFolders folders;

  setUp(() {
    // Cached loads belong to the previous test's fake clock and never finish.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'airCopy',
      packageName: 'com.khorbushko.aircopy',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    discovery = FakeDeviceDiscoveryService();
    transfer = FakeFileTransferService();
    picker = FakeFilePicker();
    folders = FakeSystemFolders();
  });

  Future<void> launch(WidgetTester tester, {double width = 460}) async {
    tester.view
      ..physicalSize = Size(width, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = ACAppSettingsRepository(
      systemLanguageCode: () => 'en',
      hostName: () => 'Mac',
    );
    await Locales.init(AppLanguages.supportedLocalization);
    final language = await repository.currentLanguage;
    await PreferenceUtils.instance.setLocale(language.code());
    await tester.pumpWidget(
      ACApp(
        key: UniqueKey(),
        settingsRepository: repository,
        saveFolder: SaveFolder(
          settingsRepository: repository,
          systemFolders: folders,
        ),
        discoveryService: discovery,
        transferService: transfer,
        filePicker: picker,
        resolveAddresses: () async => ['192.168.1.5'],
      ),
    );
    await tester.pumpAndSettle();
  }

  ThemeMode? themeMode(WidgetTester tester) =>
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

  testWidgets('language and theme apply at once and survive a restart', (
    tester,
  ) async {
    await launch(tester);
    expect(themeMode(tester), ThemeMode.system);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(themeMode(tester), ThemeMode.dark);

    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Українська'));
    await tester.pumpAndSettle();
    expect(find.text('Налаштування'), findsOneWidget);

    await launch(tester);
    expect(find.text('Пристрої поруч'), findsOneWidget);
    expect(themeMode(tester), ThemeMode.dark);
  });

  testWidgets('a rename is shown and advertised', (tester) async {
    await launch(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Desk Mac');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Desk Mac'), findsOneWidget);
    expect(discovery.self?.name, 'Desk Mac');
  });

  testWidgets('the save folder can be changed, refused and reset', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    picker.folder = '/inbox';
    await tester.tap(find.text('Save files to'));
    await tester.pumpAndSettle();
    expect(find.text('/inbox'), findsOneWidget);

    folders.refusesGrants = true;
    picker.folder = '/forbidden';
    await tester.tap(find.text('Save files to'));
    await tester.pumpAndSettle();
    expect(find.textContaining("can't be used"), findsOneWidget);
    expect(find.text('/inbox'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.restart_alt));
    await tester.pumpAndSettle();
    expect(find.text('/downloads'), findsOneWidget);
  });

  testWidgets('tapping a device picks files, then sends them', (tester) async {
    final file = File('${Directory.systemTemp.path}/aircopy_widget_test.txt')
      ..writeAsStringSync('hello');
    addTearDown(file.deleteSync);
    picker.files = [file.path];
    await launch(tester);
    discovery.show([pc]);
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.text('Office PC'));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();
    final sent = transfer.sent.single;
    expect(sent.to, pc);
    expect(sent.files.single.size, 5);

    // The cubit subscribed outside the fake clock, so events arrive there.
    Future<void> report(TransferEvent event) async {
      await tester.runAsync(() async {
        sent.controller.add(event);
        await Future<void>.delayed(Duration.zero);
      });
      await tester.pumpAndSettle();
    }

    await report(const TransferAwaitingApproval('123456'));
    expect(find.text('123 456'), findsOneWidget);
    await tester.runAsync(() => tester.tap(find.text('Codes match')));
    await tester.pump();
    expect(sent.codeConfirmed, isTrue);
    expect(find.text('Waiting for Office PC to accept'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await report(const TransferFailed(TransferFailure.declined));
    expect(find.text('The transfer was declined.'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
  });

  testWidgets('a request appears above settings and dialogs', (tester) async {
    await launch(tester);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Device name'));
    await tester.pumpAndSettle();

    final incoming = FakeIncomingTransfer(
      offer: const TransferOffer(
        senderName: 'Office PC',
        senderPlatform: DevicePlatform.windows,
        files: [OfferedFile(name: 'звіт.pdf', size: 1500000)],
      ),
    );
    transfer.receive(incoming);
    await tester.pumpAndSettle();
    expect(find.text('Office PC wants to send you files'), findsOneWidget);
    expect(find.text('1.5 MB'), findsOneWidget);
    await tester.tap(find.text('Accept'));
    await tester.pump();
    expect(incoming.accepted, isTrue);
    expect(
      find.text('Waiting for Office PC to confirm the code'),
      findsOneWidget,
    );
  });

  testWidgets('connects by address after checking it', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Connect by address'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '192.168.1');
    await tester.tap(find.text('Send'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Enter an address like'), findsOneWidget);
  });

  testWidgets('everything fits in the smallest window, in Ukrainian', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'languageCode': 'uk'});
    discovery.startError = const DiscoveryException('denied');
    await launch(tester, width: 360);
    transfer.receive(
      FakeIncomingTransfer(
        offer: TransferOffer(
          senderName: 'Дуже довга назва комп’ютера в бухгалтерії',
          senderPlatform: DevicePlatform.windows,
          files: List.filled(
            5,
            OfferedFile(name: '${'довга назва ' * 10}.pdf', size: 10),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Прийняти'), findsOneWidget);
  });

  test('both languages have the same texts and placeholders', () {
    Map<String, Object?> load(String code) =>
        jsonDecode(File('assets/locales/$code.json').readAsStringSync())
            as Map<String, Object?>;
    Set<String?> placeholders(Object? text) =>
        RegExp(r'\{\w+\}').allMatches('$text').map((m) => m[0]).toSet();

    final english = load('en');
    final ukrainian = load('uk');
    expect(ukrainian.keys.toSet(), english.keys.toSet());
    for (final key in english.keys) {
      expect(placeholders(ukrainian[key]), placeholders(english[key]));
    }
    for (final failure in TransferFailure.values) {
      expect(english, contains('failure.${failure.name.toLowerCase()}'));
    }
  });
}
