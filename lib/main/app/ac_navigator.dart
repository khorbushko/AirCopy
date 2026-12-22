import 'package:aircopy/features/settings/view/language_view.dart';
import 'package:aircopy/features/settings/view/settings_view.dart';
import 'package:aircopy/features/home/view/home_view.dart';
import 'package:flutter/material.dart';

enum AppNavRoute {
  root('/'),
  settings('/settings'),
  language('/settings/language');

  const AppNavRoute(this.path);

  final String path;
}

abstract final class AppNavigator {
  static Route<dynamic> generateNamedRoutes(RouteSettings settings) {
    final route = AppNavRoute.values.firstWhere(
      (route) => route.path == settings.name,
      orElse: () => throw Exception('Invalid route: ${settings.name}'),
    );
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => switch (route) {
        AppNavRoute.root => const HomeView(),
        AppNavRoute.settings => const SettingsView(),
        AppNavRoute.language => const LanguageView(),
      },
    );
  }

  static Future<T?> navigateWith<T extends Object?>(
    BuildContext context, {
    required AppNavRoute to,
    Object? arguments,
  }) => Navigator.of(context).pushNamed(to.path, arguments: arguments);
}
