import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

/// Six digits in two groups, so they are easy to compare across a room.
final class ACPairingCodeView extends StatelessWidget {
  const ACPairingCodeView({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final middle = code.length ~/ 2;
    return Semantics(
      label: code.split('').join(' '),
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${code.substring(0, middle)} ${code.substring(middle)}',
          style: TextStyle(
            color: context.theme.ink,
            fontSize: 40,
            fontWeight: FontWeight.w600,
            letterSpacing: 4,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
