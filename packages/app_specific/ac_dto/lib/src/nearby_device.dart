import 'package:equatable/equatable.dart';

import 'device_platform.dart';

final class NearbyDevice extends Equatable {
  const NearbyDevice({
    required this.id,
    required this.name,
    required this.hosts,
    required this.port,
    this.platform = DevicePlatform.unknown,
  });

  final String id;
  final String name;
  final DevicePlatform platform;

  /// IP addresses or host names. Not all are necessarily reachable, e.g. those
  /// of a virtual network adapter.
  final List<String> hosts;
  final int port;

  @override
  List<Object?> get props => [id, name, platform, hosts, port];
}
