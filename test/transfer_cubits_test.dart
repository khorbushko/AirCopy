import 'package:ac_storage/ac_storage.dart';
import 'package:ac_transfer/testing.dart';
import 'package:aircopy/features/transfer/cubit/receive_cubit.dart';
import 'package:aircopy/features/transfer/cubit/receive_state.dart';
import 'package:aircopy/features/transfer/cubit/send_cubit.dart';
import 'package:aircopy/features/transfer/cubit/send_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  const self = LocalDevice(
    id: 'me',
    name: 'Mac',
    platform: DevicePlatform.macos,
  );
  const pc = NearbyDevice(id: 'pc', name: 'PC', hosts: ['h'], port: 1);
  const file = LocalFile(path: '/a', name: 'a', size: 4);
  const progress = TransferProgress(
    fileName: 'a',
    fileNumber: 1,
    fileCount: 1,
    transferredBytes: 2,
    totalBytes: 4,
  );

  late FakeFileTransferService service;
  setUp(() => service = FakeFileTransferService());
  tearDown(() => service.dispose());

  group('SendCubit', () {
    late SendCubit cubit;
    setUp(() => cubit = SendCubit(transferService: service));
    tearDown(() => cubit.close());

    void send() => cubit.send(self: self, to: pc, files: const [file]);

    test('follows a transfer to the end', () async {
      send();
      expect(cubit.state.step, SendStep.connecting);
      expect(cubit.state.deviceName, 'PC');
      final events = service.sent.single.controller;

      events.add(const TransferAwaitingApproval('123456'));
      await pumpEventQueue();
      expect(cubit.state.step, SendStep.comparingCodes);
      expect(cubit.state.code, '123456');
      expect(service.sent.single.codeConfirmed, isFalse);

      cubit.confirmCode();
      expect(service.sent.single.codeConfirmed, isTrue);
      expect(cubit.state.step, SendStep.awaitingApproval);

      events.add(const TransferRunning(progress));
      await pumpEventQueue();
      expect(cubit.state.progress?.fraction, 0.5);

      events.add(const TransferCompleted());
      await pumpEventQueue();
      expect(cubit.state.step, SendStep.completed);
      cubit.dismiss();
      expect(cubit.state, const SendState());
    });

    test('ignores a second send and an empty selection', () {
      cubit.send(self: self, to: pc, files: const []);
      expect(service.sent, isEmpty);
      send();
      send();
      expect(service.sent, hasLength(1));
    });

    test('shows a failure and can send again', () async {
      send();
      service.sent.single.controller.add(
        const TransferFailed(TransferFailure.declined),
      );
      await pumpEventQueue();
      expect(cubit.state.step, SendStep.failed);
      expect(cubit.state.failure, TransferFailure.declined);
      send();
      expect(service.sent, hasLength(2));
      expect(cubit.state.failure, isNull);
    });

    test('cancelling closes the card without an error', () async {
      send();
      cubit.dismiss();
      expect(cubit.state.step, SendStep.connecting);
      cubit.cancel();
      await pumpEventQueue();
      expect(service.sent.single.cancelled, isTrue);
      expect(cubit.state, const SendState());
    });
  });

  group('ReceiveCubit', () {
    const offer = TransferOffer(
      senderName: 'PC',
      senderPlatform: DevicePlatform.windows,
      files: [OfferedFile(name: 'a', size: 4)],
    );
    late FakeSystemFolders folders;
    late ReceiveCubit cubit;
    late FakeIncomingTransfer incoming;

    setUp(() {
      folders = FakeSystemFolders();
      cubit = ReceiveCubit(
        transferService: service,
        saveFolder: SaveFolder(
          settingsRepository: ACAppSettingsRepository(),
          systemFolders: folders,
        ),
      );
      incoming = FakeIncomingTransfer(offer: offer);
    });
    tearDown(() => cubit.close());

    test('asks, receives and reveals the saved file', () async {
      service.receive(incoming);
      expect(cubit.state.step, ReceiveStep.requested);
      expect(cubit.state.offer, offer);
      expect(cubit.state.code, '123456');

      cubit.accept();
      expect(incoming.accepted, isTrue);
      expect(cubit.state.step, ReceiveStep.awaitingSender);
      incoming.controller
        ..add(const TransferRunning(progress))
        ..add(const TransferCompleted(savedPaths: ['/downloads/a']));
      await pumpEventQueue();
      expect(cubit.state.step, ReceiveStep.completed);
      await cubit.revealSavedFiles();
      expect(folders.revealed, ['/downloads/a']);
    });

    test('declining closes the card', () async {
      service.receive(incoming);
      cubit.decline();
      await pumpEventQueue();
      expect(incoming.declined, isTrue);
      expect(cubit.state, const ReceiveState());
    });

    test('a sender that gives up is reported', () async {
      service.receive(incoming);
      incoming.controller.add(
        const TransferFailed(TransferFailure.cancelledByPeer),
      );
      await pumpEventQueue();
      expect(cubit.state.step, ReceiveStep.failed);
      expect(cubit.state.failure, TransferFailure.cancelledByPeer);
    });

    test('a new request replaces the previous result', () async {
      service.receive(incoming);
      incoming.controller.add(const TransferCompleted(savedPaths: ['/x']));
      await pumpEventQueue();
      service.receive(FakeIncomingTransfer(offer: offer, code: '000001'));
      expect(cubit.state.step, ReceiveStep.requested);
      expect(cubit.state.code, '000001');
      expect(cubit.state.savedPaths, isEmpty);
    });
  });
}
