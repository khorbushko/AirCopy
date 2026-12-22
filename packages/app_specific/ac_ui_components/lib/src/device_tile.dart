import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

import 'grouped_rows.dart';

final class ACDeviceTile extends StatelessWidget {
  const ACDeviceTile({
    super.key,
    required this.name,
    required this.icon,
    required this.onTap,
    this.description,
  });

  final String name;
  final IconData icon;
  final String? description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return ACGroupedRow(
      title: name,
      subtitle: description,
      leading: Icon(icon, size: 24, color: colors.primary),
      trailing: Icon(Icons.arrow_upward, size: 18, color: colors.gray),
      onTap: onTap,
    );
  }
}
