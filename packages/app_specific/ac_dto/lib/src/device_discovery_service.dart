import 'local_device.dart';
import 'nearby_device.dart';

abstract interface class DeviceDiscoveryService {
  List<NearbyDevice> get devices;
  Stream<List<NearbyDevice>> get devicesChanges;

  /// Starts looking for devices and advertises [self] on [port].
  Future<void> start({required LocalDevice self, required int port});

  /// Re-advertises this device, e.g. after a rename.
  Future<void> updateSelf(LocalDevice self);

  Future<void> stop();
  Future<void> dispose();
}

final class DiscoveryException implements Exception {
  const DiscoveryException(this.message);

  final String message;

  @override
  String toString() => 'DiscoveryException: $message';
}
