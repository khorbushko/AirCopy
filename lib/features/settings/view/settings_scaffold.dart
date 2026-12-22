import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

final class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Scaffold(
      backgroundColor: colors.lightBackground,
      appBar: AppBar(
        backgroundColor: colors.lightBackground,
        surfaceTintColor: Colors.transparent,
        title: Text(title, style: const TextStyle(fontSize: 18)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
