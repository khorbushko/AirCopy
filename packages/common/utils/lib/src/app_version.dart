import 'package:package_info_plus/package_info_plus.dart';

final class AppVersionFetcher {
  static Future<String> fetchAppVersion() async {
    PackageInfo info = await PackageInfo.fromPlatform();
    return info.version.split('+').first.split('.').take(3).join('.');
  }
}
