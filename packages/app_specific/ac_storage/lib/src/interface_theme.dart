import 'package:flutter/material.dart';

enum InterfaceTheme {
  dark(0),
  light(1),
  system(2);

  final int rawValue;
  const InterfaceTheme(this.rawValue);

  static InterfaceTheme fromRawValue(int i) {
    return InterfaceTheme.values.firstWhere(
      (x) => x.rawValue == i,
      orElse: () => InterfaceTheme.system,
    );
  }
}

extension ThemeType on InterfaceTheme {
  ThemeMode mode() {
    switch (this) {
      case InterfaceTheme.light:
        return ThemeMode.light;
      case InterfaceTheme.dark:
        return ThemeMode.dark;
      case InterfaceTheme.system:
        return ThemeMode.system;
    }
  }
}
