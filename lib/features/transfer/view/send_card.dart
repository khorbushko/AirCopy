import 'package:ac_styleguide/ac_styleguide.dart';
import 'package:ac_ui_components/ac_ui_components.dart';
import 'package:aircopy/features/shared/view/ac_strings.dart';
import 'package:aircopy/features/transfer/cubit/send_cubit.dart';
import 'package:aircopy/features/transfer/cubit/send_state.dart';
import 'package:aircopy/features/transfer/view/transfer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

final class SendCard extends StatelessWidget {
  const SendCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SendCubit>().state;
    final cubit = context.read<SendCubit>();
    final name = {'name': state.deviceName};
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
      SendStep.idle => const SizedBox.shrink(),
      SendStep.connecting => TransferCard(
        title: context.tr('send.connecting', name),
        content: const [LinearProgressIndicator()],
        actions: [cancel],
      ),
      SendStep.comparingCodes => TransferCard(
        title: context.tr('send.compare', name),
        content: [
          ACPairingCodeView(code: state.code!),
          TransferNote(context.tr('send.code', name)),
        ],
        actions: [
          cancel,
          TransferAction(
            title: context.tr('send.confirm'),
            style: ACAppButtonStyle.primary,
            onTap: cubit.confirmCode,
          ),
        ],
      ),
      SendStep.awaitingApproval => TransferCard(
        title: context.tr('send.waiting', name),
        content: [
          ACPairingCodeView(code: state.code!),
          const LinearProgressIndicator(),
        ],
        actions: [cancel],
      ),
      SendStep.running => TransferCard(
        title: context.tr('send.running', name),
        content: [TransferProgressView(progress: state.progress!)],
        actions: [cancel],
      ),
      SendStep.completed => TransferCard(
        title: context.tr('send.completed', name),
        content: const [TransferResultIcon(succeeded: true)],
        actions: [done],
      ),
      SendStep.failed => TransferCard(
        title: context.tr('send.failed', name),
        content: [
          const TransferResultIcon(succeeded: false),
          TransferNote(context.failureText(state.failure!)),
        ],
        actions: [done],
      ),
    };
  }
}
