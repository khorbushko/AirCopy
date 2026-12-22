import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:ac_storage/ac_storage.dart';
import 'package:ac_utils/ac_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';
import 'package:utils/utils.dart';

import 'main/app/ac_app.dart';

part 'main/main_localization.dart';
part 'main/main_error_handle.dart';

void main() async {
  _runAppWithErrorHandle(() async {
    WidgetsFlutterBinding.ensureInitialized();

    final settingsRepository = ACAppSettingsRepository();
    await _registerLocalization(settingsRepository);

    runApp(ACApp(settingsRepository: settingsRepository));
  });
}
