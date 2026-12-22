import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:flutter/material.dart';

/// Rounded surface holding a list of rows.
final class ACGroupedSurface extends StatelessWidget {
  const ACGroupedSurface({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Material(
      color: colors.background,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0)
              Divider(height: 1, thickness: 1, color: colors.lightDustGray),
            child,
          ],
        ],
      ),
    );
  }
}

final class ACGroupedRow extends StatelessWidget {
  const ACGroupedRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Set for rows that are one of several choices.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    final selected = this.selected;
    final row = InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
          child: Row(
            children: [
              if (leading case final leading?) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: context.theme.ink, fontSize: 14),
                    ),
                    if (subtitle case final subtitle?)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.gray, fontSize: 12),
                      ),
                  ],
                ),
              ),
              if (selected != null)
                Icon(
                  Icons.check,
                  size: 18,
                  color: selected ? colors.primary : Colors.transparent,
                ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
    return selected == null
        ? row
        : Semantics(
            selected: selected,
            inMutuallyExclusiveGroup: true,
            child: row,
          );
  }
}

final class ACSectionLabel extends StatelessWidget {
  const ACSectionLabel(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        label,
        style: TextStyle(
          color: context.theme.appColors.gray,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
