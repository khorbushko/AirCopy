import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

/// Frame that lights up while files are dragged over it. Receiving the drop is
/// up to the caller.
final class ACDropArea extends StatelessWidget {
  const ACDropArea({super.key, required this.highlighted, required this.child});

  final bool highlighted;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: 0.12),
                colors.background,
              )
            : colors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? colors.primary : colors.lightGray,
          width: 1.5,
        ),
      ),
      child: child,
    );
  }
}
