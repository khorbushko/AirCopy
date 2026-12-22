import 'package:ac_dto/ac_dto.dart';
import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:aircopy/features/transfer/cubit/receive_cubit.dart';
import 'package:aircopy/features/transfer/cubit/receive_state.dart';
import 'package:aircopy/features/transfer/view/transfer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class ReceiveCard extends StatelessWidget {
  const ReceiveCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ReceiveCubit>().state;
    final offer = state.offer;
    if (offer == null) {
      return const SizedBox.shrink();
    }
    final cubit = context.read<ReceiveCubit>();
    final name = {'name': offer.senderName};
    final cancel = TransferAction(
      title: context.tr('common.cancel'),
      onTap: cubit.cancel,
    );
    final done = TransferAction(
      title: context.tr('common.done'),
      style: ACAppButtonStyle.primary,
      onTap: cubit.dismiss,
    );
    return switch (state.step) {
      ReceiveStep.idle => const SizedBox.shrink(),
      ReceiveStep.requested => TransferCard(
        title: context.tr('receive.requested', name),
        content: [
          _OfferedFiles(offer: offer),
          ACPairingCodeView(code: state.code!),
          TransferNote(context.tr('receive.code', name)),
        ],
        actions: [
          TransferAction(
            title: context.tr('receive.decline'),
            onTap: cubit.decline,
          ),
          TransferAction(
            title: context.tr('receive.accept'),
            style: ACAppButtonStyle.primary,
            onTap: cubit.accept,
          ),
        ],
      ),
      ReceiveStep.awaitingSender => TransferCard(
        title: context.tr('receive.waiting', name),
        content: [
          ACPairingCodeView(code: state.code!),
          const LinearProgressIndicator(),
        ],
        actions: [cancel],
      ),
      ReceiveStep.running => TransferCard(
        title: context.tr('receive.running', name),
        content: [TransferProgressView(progress: state.progress!)],
        actions: [cancel],
      ),
      ReceiveStep.completed => TransferCard(
        title: context.tr('receive.completed', name),
        content: [
          const TransferResultIcon(succeeded: true),
          _OfferedFiles(offer: offer),
        ],
        actions: [
          TransferAction(
            title: context.tr('receive.reveal'),
            onTap: cubit.revealSavedFiles,
          ),
          done,
        ],
      ),
      ReceiveStep.failed => TransferCard(
        title: context.tr('receive.failed', name),
        content: [
          const TransferResultIcon(succeeded: false),
          TransferNote(context.failureText(state.failure!)),
        ],
        actions: [done],
      ),
    };
  }
}

final class _OfferedFiles extends StatelessWidget {
  const _OfferedFiles({required this.offer});

  static const _maxShown = 3;

  final TransferOffer offer;

  @override
  Widget build(BuildContext context) {
    final hidden = offer.files.length - _maxShown;
    final style = TextStyle(color: context.theme.ink, fontSize: 14);
    return Column(
      children: [
        for (final file in offer.files.take(_maxShown))
          Text(
            file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        if (hidden > 0)
          Text(context.tr('receive.more', {'count': hidden}), style: style),
        const SizedBox(height: 2),
        TransferNote(context.fileSize(offer.totalSize)),
      ],
    );
  }
}
