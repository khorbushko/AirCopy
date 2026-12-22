import 'package:aircopy/features/transfer/cubit/receive_cubit.dart';
import 'package:aircopy/features/transfer/cubit/receive_state.dart';
import 'package:aircopy/features/transfer/cubit/send_cubit.dart';
import 'package:aircopy/features/transfer/cubit/send_state.dart';
import 'package:aircopy/features/transfer/view/receive_card.dart';
import 'package:aircopy/features/transfer/view/send_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows running transfers above every screen and dialog, because a request
/// can arrive at any time.
final class TransferOverlay extends StatelessWidget {
  const TransferOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isSending = context.select(
      (SendCubit cubit) => cubit.state.step != SendStep.idle,
    );
    final isReceiving = context.select(
      (ReceiveCubit cubit) => cubit.state.step != ReceiveStep.idle,
    );
    final isCovered = isSending || isReceiving;
    return Stack(
      children: [
        ExcludeFocus(
          excluding: isCovered,
          child: ExcludeSemantics(excluding: isCovered, child: child),
        ),
        if (isCovered) ...[
          const ModalBarrier(dismissible: false, color: Colors.black54),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16,
                  children: [
                    if (isReceiving) const ReceiveCard(),
                    if (isSending) const SendCard(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
