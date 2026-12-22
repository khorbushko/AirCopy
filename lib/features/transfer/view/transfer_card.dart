import 'package:ac_dto/ac_dto.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:flutter/material.dart';

final class TransferCard extends StatelessWidget {
  const TransferCard({
    super.key,
    required this.title,
    required this.actions,
    this.content = const [],
  });

  final String title;
  final List<Widget> content;
  final List<TransferAction> actions;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.theme.appColors.background,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: context.theme.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final widget in content) ...[
              const SizedBox(height: 14),
              widget,
            ],
            const SizedBox(height: 18),
            Row(
              children: [for (final action in actions) Expanded(child: action)],
            ),
          ],
        ),
      ),
    );
  }
}

final class TransferAction extends StatelessWidget {
  const TransferAction({
    super.key,
    required this.title,
    required this.onTap,
    this.style = ACAppButtonStyle.secondary,
  });

  final String title;
  final VoidCallback onTap;
  final ACAppButtonStyle style;

  @override
  Widget build(BuildContext context) {
    return ACAppStyledButton.styled(
      context: context,
      style: style,
      title: title,
      customFontSize: 14,
      fixedHeight: false,
      onTap: onTap,
    );
  }
}

final class TransferNote extends StatelessWidget {
  const TransferNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: context.theme.appColors.gray,
        fontSize: 13,
        height: 1.35,
      ),
    );
  }
}

final class TransferProgressView extends StatelessWidget {
  const TransferProgressView({super.key, required this.progress});

  final TransferProgress progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress.fraction,
            minHeight: 8,
            color: colors.primary,
            backgroundColor: colors.lightDustGray,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          context.tr('progress.file', {
            'number': progress.fileNumber,
            'count': progress.fileCount,
            'name': progress.fileName,
          }),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: context.theme.ink, fontSize: 13),
        ),
        const SizedBox(height: 2),
        Text(
          context.tr('progress.bytes', {
            'done': context.fileSize(progress.transferredBytes),
            'total': context.fileSize(progress.totalBytes),
          }),
          style: TextStyle(color: colors.gray, fontSize: 12),
        ),
      ],
    );
  }
}

final class TransferResultIcon extends StatelessWidget {
  const TransferResultIcon({super.key, required this.succeeded});

  final bool succeeded;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Icon(
      succeeded ? Icons.check_circle_outline : Icons.error_outline,
      size: 44,
      color: succeeded ? colors.green : colors.error,
    );
  }
}
