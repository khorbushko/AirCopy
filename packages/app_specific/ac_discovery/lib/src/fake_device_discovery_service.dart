import 'dart:async';

import 'package:ac_dto/ac_dto.dart';

final class FakeDeviceDiscoveryService implements DeviceDiscoveryService {
  final _changes = StreamController<List<NearbyDevice>>.broadcast(sync: true);

  DiscoveryException? startError;
  LocalDevice? self;
  int? port;
  int starts = 0;

  @override
  List<NearbyDevice> devices = const [];

  @override
  Stream<List<NearbyDevice>> get devicesChanges => _changes.stream;

  void show(List<NearbyDevice> found) {
    devices = found;
    _changes.add(found);
  }

  @override
  Future<void> start({required LocalDevice self, required int port}) async {
    starts++;
    if (startError case final error?) {
      throw error;
    }
    this.self = self;
    this.port = port;
  }

  @override
  Future<void> updateSelf(LocalDevice self) async => this.self = self;

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() => _changes.close();
}
