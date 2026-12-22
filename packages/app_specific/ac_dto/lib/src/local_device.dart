import 'package:equatable/equatable.dart';

import 'device_platform.dart';

/// This device, as it presents itself to others.
final class LocalDevice extends Equatable {
  const LocalDevice({
    required this.id,
    required this.name,
    required this.platform,
  });

  /// Random and regenerated on every launch, so it cannot be used to track a
  /// device between sessions.
  final String id;
  final String name;
  final DevicePlatform platform;

  LocalDevice copyWith({String? name}) =>
      LocalDevice(id: id, name: name ?? this.name, platform: platform);

  @override
  List<Object?> get props => [id, name, platform];
}
