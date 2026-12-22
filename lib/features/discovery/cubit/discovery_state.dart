import 'package:ac_dto/ac_dto.dart';
import 'package:equatable/equatable.dart';

enum DiscoveryStatus {
  starting,
  online,

  /// Can receive, but neither finds others nor is found.
  hidden,

  /// Cannot receive; sending by address still works.
  offline,
}

final class DiscoveryState extends Equatable {
  const DiscoveryState({
    this.status = DiscoveryStatus.starting,
    this.self,
    this.devices = const [],
    this.address,
  });

  final DiscoveryStatus status;
  final LocalDevice? self;
  final List<NearbyDevice> devices;

  /// What to type on the other device under "Connect by address".
  final String? address;

  DiscoveryState copyWith({
    DiscoveryStatus? status,
    LocalDevice? self,
    List<NearbyDevice>? devices,
    String? address,
  }) {
    return DiscoveryState(
      status: status ?? this.status,
      self: self ?? this.self,
      devices: devices ?? this.devices,
      address: address ?? this.address,
    );
  }

  @override
  List<Object?> get props => [status, self, devices, address];
}
