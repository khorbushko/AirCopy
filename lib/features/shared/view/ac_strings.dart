import 'package:ac_dto/ac_dto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

extension ACStrings on BuildContext {
  /// Localized text with each `{name}` replaced by `values[name]`.
  String tr(String key, [Map<String, Object> values = const {}]) {
    final text = Locales.string(this, key);
    return text.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (match) => '${values[match[1]] ?? match[0]}',
    );
  }

  String fileSize(int bytes) {
    const units = ['b', 'kb', 'mb', 'gb', 'tb'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1000 && unit < units.length - 1) {
      value /= 1000;
      unit++;
    }
    final digits = unit > 0 && value < 10 ? 1 : 0;
    final number = value.toStringAsFixed(digits);
    final separator = Localizations.localeOf(this).languageCode == 'uk'
        ? ','
        : '.';
    return '${number.replaceFirst('.', separator)} ${tr('unit.${units[unit]}')}';
  }

  String failureText(TransferFailure failure) =>
      tr('failure.${failure.name.toLowerCase()}');
}

IconData platformIcon(DevicePlatform platform) => switch (platform) {
  DevicePlatform.macos => Icons.laptop_mac,
  DevicePlatform.windows => Icons.laptop_windows,
  DevicePlatform.android => Icons.phone_android,
  DevicePlatform.ios => Icons.phone_iphone,
  DevicePlatform.unknown => Icons.devices,
};
