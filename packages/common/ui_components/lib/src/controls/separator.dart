import 'package:flutter/material.dart';

final class Separator extends StatelessWidget {
  const Separator({
    super.key,
    this.size = 1,
    this.horizontal = true,
    this.backgroundColor = Colors.white,
  });

  final Color backgroundColor;
  final double size;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    return horizontal
        ? Container(
            width: double.infinity,
            height: size,
            color: backgroundColor,
          )
        : Container(width: size, color: backgroundColor);
  }
}
