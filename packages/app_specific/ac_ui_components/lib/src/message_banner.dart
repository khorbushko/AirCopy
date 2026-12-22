import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

final class ACMessageBanner extends StatelessWidget {
  const ACMessageBanner({
    super.key,
    required this.message,
    required this.actionTitle,
    required this.onAction,
  });

  final String message;
  final String actionTitle;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.error),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: TextStyle(color: context.theme.ink, fontSize: 13),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: onAction, child: Text(actionTitle)),
          ),
        ],
      ),
    );
  }
}
