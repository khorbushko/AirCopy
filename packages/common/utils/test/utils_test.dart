import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:utils/utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('app version returns the first three version components', () async {
    PackageInfo.setMockInitialValues(
      appName: 'App',
      packageName: 'example.app',
      version: '2.8.15+301',
      buildNumber: '301',
      buildSignature: '',
    );

    expect(await AppVersionFetcher.fetchAppVersion(), '2.8.15');
  });
}
