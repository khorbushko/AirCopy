import 'dart:io';

import 'package:ac_discovery/testing.dart';
import 'package:ac_transfer/testing.dart' show FakeFileTransferService;
import 'package:aircopy/features/discovery/cubit/device_address.dart';
import 'package:aircopy/features/discovery/cubit/discovery_cubit.dart';
import 'package:aircopy/features/discovery/cubit/discovery_state.dart';
import 'package:aircopy/features/files/cubit/files_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  group('DiscoveryCubit', () {
    late FakeDeviceDiscoveryService discovery;
    late FakeFileTransferService transfer;
    late DiscoveryCubit cubit;
    late List<String> addresses;

    setUp(() {
      discovery = FakeDeviceDiscoveryService();
      transfer = FakeFileTransferService(port: 5000);
      addresses = ['192.168.1.5'];
      cubit = DiscoveryCubit(
        discoveryService: discovery,
        transferService: transfer,
        platform: DevicePlatform.macos,
        resolveAddresses: () async => addresses,
      );
    });
    tearDown(() => cubit.close());

    test('goes online and lists devices', () async {
      await cubit.start(deviceName: 'Mac');
      expect(cubit.state.status, DiscoveryStatus.online);
      expect(cubit.state.address, '192.168.1.5:5000');
      expect(discovery.port, 5000);
      expect(discovery.self?.name, 'Mac');

      const pc = NearbyDevice(id: 'pc', name: 'PC', hosts: ['h'], port: 1);
      discovery.show([pc]);
      expect(cubit.state.devices, [pc]);
    });

    test('a rename keeps the id', () async {
      await cubit.start(deviceName: 'Mac');
      final id = discovery.self?.id;
      await cubit.rename('Laptop');
      expect(discovery.self?.name, 'Laptop');
      expect(discovery.self?.id, id);
    });

    test('is hidden when discovery fails, until a retry succeeds', () async {
      discovery.startError = const DiscoveryException('denied');
      await cubit.start(deviceName: 'Mac');
      expect(cubit.state.status, DiscoveryStatus.hidden);
      discovery.startError = null;
      await cubit.retry();
      expect(cubit.state.status, DiscoveryStatus.online);
    });

    test('is offline when it cannot receive', () async {
      transfer.startError = const SocketException('no');
      await cubit.start(deviceName: 'Mac');
      expect(cubit.state.status, DiscoveryStatus.offline);
      expect(discovery.starts, 0);
    });

    test('shows the new address after the network changes', () async {
      await cubit.start(deviceName: 'Mac');
      addresses = ['172.20.10.2'];
      await cubit.refreshAddress();
      expect(cubit.state.address, '172.20.10.2:5000');
      addresses = [];
      await cubit.refreshAddress();
      expect(cubit.state.address, isEmpty);
    });
  });

  group('DeviceAddress', () {
    test('accepts IPs and host names, with or without a port', () {
      expect(
        DeviceAddress.parse(' 192.168.1.20 '),
        const DeviceAddress(host: '192.168.1.20'),
      );
      expect(
        DeviceAddress.parse('my-pc.local:5000'),
        const DeviceAddress(host: 'my-pc.local', port: 5000),
      );
      expect(const DeviceAddress(host: 'pc').toString(), 'pc');
    });

    test('rejects anything else', () {
      for (final text in [
        '',
        '192.168.1',
        '192.168.1.256',
        '1.2.3.4:0',
        '1.2.3.4:70000',
        'http://1.2.3.4',
        'a b',
      ]) {
        expect(DeviceAddress.parse(text), isNull, reason: text);
      }
    });
  });

  group('FilesCubit', () {
    late Directory folder;
    late FilesCubit cubit;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('ac_files');
      cubit = FilesCubit(filePicker: FakeFilePicker());
    });
    tearDown(() async {
      await cubit.close();
      await folder.delete(recursive: true);
    });

    test('adds files once, skips folders and missing paths', () async {
      final file = File('${folder.path}${Platform.pathSeparator}a.txt');
      await file.writeAsString('1234');
      await cubit.add([file.path, folder.path, '${folder.path}/missing']);
      await cubit.add([file.path]);
      expect(cubit.state.files.single.name, 'a.txt');
      expect(cubit.state.totalSize, 4);
      expect(cubit.state.skippedFolders, 1);
      cubit.remove(cubit.state.files.single);
      expect(cubit.state.files, isEmpty);
    });
  });
}
