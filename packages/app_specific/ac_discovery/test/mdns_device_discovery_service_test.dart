import 'package:ac_discovery/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const self = LocalDevice(
    id: 'me',
    name: 'Mac',
    platform: DevicePlatform.macos,
  );

  late _FakePlatform platform;
  late MdnsDeviceDiscoveryService service;
  late List<String> addresses;

  setUp(() {
    platform = _FakePlatform();
    addresses = ['192.168.1.5', '10.0.0.2'];
    service = MdnsDeviceDiscoveryService(
      platform: platform,
      resolveAddresses: () async => addresses,
      addressCheckInterval: const Duration(milliseconds: 20),
    );
  });
  tearDown(() => service.dispose());

  MdnsService remote(String id, String name) => ServiceRecord.encode(
    LocalDevice(id: id, name: name, platform: DevicePlatform.windows),
    port: 4000,
    addresses: ['192.168.1.9'],
  );

  test('a device survives the trip through a service record', () {
    final record = ServiceRecord.encode(
      const LocalDevice(
        id: 'id1',
        name: 'Ноутбук v2.0',
        platform: DevicePlatform.windows,
      ),
      port: 4000,
      addresses: ['192.168.1.9', '10.0.0.3'],
    );
    expect(record.name, 'id1');
    expect(
      ServiceRecord.decode(record),
      const NearbyDevice(
        id: 'id1',
        name: 'Ноутбук v2.0',
        platform: DevicePlatform.windows,
        hosts: ['192.168.1.9', '10.0.0.3'],
        port: 4000,
      ),
    );
  });

  test('a record without a name or an address is ignored', () {
    const service = MdnsService(name: 'x', type: ServiceRecord.type, port: 1);
    expect(ServiceRecord.decode(service), isNull);
  });

  test('lists other devices by name, without this one', () async {
    await service.start(self: self, port: 5000);
    platform.show([
      remote('b', 'beta'),
      remote('a', 'Alpha'),
      remote('me', 'Mac'),
    ]);
    expect(service.devices.map((device) => device.name), ['Alpha', 'beta']);
  });

  test('a rename replaces the advertisement', () async {
    await service.start(self: self, port: 5000);
    await service.updateSelf(self.copyWith(name: 'New name'));
    expect(platform.advertised.single.txt['name'], 'New name');
    expect(platform.advertised.single.port, 5000);
  });

  test('a rename during startup leaves a single advertisement', () async {
    final starting = service.start(self: self, port: 5000);
    final renaming = service.updateSelf(self.copyWith(name: 'New name'));
    await Future.wait([starting, renaming]);
    expect(platform.advertised.single.txt['name'], 'New name');
  });

  test('joining another network updates the advertised addresses', () async {
    await service.start(self: self, port: 5000);
    addresses = ['172.20.10.2'];
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(platform.advertised.single.txt['ip'], '172.20.10.2');
  });

  test('stopping withdraws everything and empties the list', () async {
    await service.start(self: self, port: 5000);
    platform.show([remote('a', 'Alpha')]);
    await service.stop();
    expect(platform.advertised, isEmpty);
    expect(platform.browsing, isFalse);
    expect(service.devices, isEmpty);
  });

  test('a platform failure is reported and can be retried', () async {
    platform.failBrowsing = true;
    await expectLater(
      service.start(self: self, port: 5000),
      throwsA(isA<DiscoveryException>()),
    );
    expect(platform.advertised, isEmpty);
    platform.failBrowsing = false;
    await service.start(self: self, port: 5000);
    expect(platform.browsing, isTrue);
  });
}

final class _FakePlatform implements MdnsPlatform {
  final advertised = <MdnsService>[];
  bool failBrowsing = false;
  void Function(List<MdnsService>)? _onChanged;

  bool get browsing => _onChanged != null;

  void show(List<MdnsService> services) => _onChanged!(services);

  @override
  Future<MdnsHandle> advertise(MdnsService service) async {
    advertised.add(service);
    return _FakeHandle(() => advertised.remove(service));
  }

  @override
  Future<MdnsHandle> browse(
    String type, {
    required void Function(List<MdnsService> services) onChanged,
  }) async {
    if (failBrowsing) {
      throw const MdnsException('denied');
    }
    _onChanged = onChanged;
    return _FakeHandle(() => _onChanged = null);
  }
}

final class _FakeHandle implements MdnsHandle {
  const _FakeHandle(this._onStop);

  final void Function() _onStop;

  @override
  Future<void> stop() async => _onStop();
}
