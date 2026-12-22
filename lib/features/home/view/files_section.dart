import 'package:ac_dto/ac_dto.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:aircopy/features/files/cubit/files_cubit.dart';
import 'package:aircopy/features/files/cubit/files_state.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class FilesSection extends StatefulWidget {
  const FilesSection({super.key});

  @override
  State<FilesSection> createState() => _FilesSectionState();
}

final class _FilesSectionState extends State<FilesSection> {
  bool _isDraggedOver = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FilesCubit>();
    return DropTarget(
      onDragEntered: (_) => setState(() => _isDraggedOver = true),
      onDragExited: (_) => setState(() => _isDraggedOver = false),
      onDragDone: (details) {
        setState(() => _isDraggedOver = false);
        cubit.add([for (final file in details.files) file.path]);
      },
      child: ACDropArea(
        highlighted: _isDraggedOver,
        child: BlocConsumer<FilesCubit, FilesState>(
          listenWhen: (previous, current) =>
              current.skippedFolders > previous.skippedFolders,
          listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('home.files.skipped'))),
          ),
          builder: (context, state) => state.files.isEmpty
              ? _EmptyFiles(onChoose: cubit.pick)
              : _ChosenFiles(state: state, cubit: cubit),
        ),
      ),
    );
  }
}

final class _EmptyFiles extends StatelessWidget {
  const _EmptyFiles({required this.onChoose});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Icon(
          Icons.file_upload_outlined,
          size: 36,
          color: context.theme.appColors.primary,
        ),
        const SizedBox(height: 8),
        Text(
          context.tr('home.files.empty'),
          textAlign: TextAlign.center,
          style: TextStyle(color: context.theme.ink, fontSize: 16),
        ),
        const SizedBox(height: 12),
        ACAppStyledButton.styled(
          context: context,
          style: ACAppButtonStyle.primary,
          title: context.tr('home.files.choose'),
          fullWidth: false,
          customFontSize: 14,
          fixedHeight: false,
          onTap: onChoose,
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

final class _ChosenFiles extends StatelessWidget {
  const _ChosenFiles({required this.state, required this.cubit});

  static const _maxListHeight = 200.0;

  final FilesState state;
  final FilesCubit cubit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('home.files.summary', {
            'count': state.files.length,
            'size': context.fileSize(state.totalSize),
          }),
          style: TextStyle(
            color: context.theme.ink,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: _maxListHeight),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: state.files.length,
            itemBuilder: (context, index) => _FileRow(
              file: state.files[index],
              onRemove: () => cubit.remove(state.files[index]),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: cubit.pick,
              child: Text(context.tr('home.files.add')),
            ),
            TextButton(
              onPressed: cubit.clear,
              child: Text(context.tr('home.files.clear')),
            ),
          ],
        ),
      ],
    );
  }
}

final class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.onRemove});

  final LocalFile file;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.theme.appColors;
    return Row(
      children: [
        Expanded(
          child: Text(
            file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: context.theme.ink, fontSize: 13),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          context.fileSize(file.size),
          style: TextStyle(color: colors.gray, fontSize: 12),
        ),
        IconButton(
          tooltip: context.tr('home.files.remove'),
          visualDensity: VisualDensity.compact,
          iconSize: 16,
          color: colors.gray,
          icon: const Icon(Icons.close),
          onPressed: onRemove,
        ),
      ],
    );
  }
}
