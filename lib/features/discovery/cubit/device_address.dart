import 'package:ac_dto/ac_dto.dart';
import 'package:equatable/equatable.dart';

/// Address typed by hand. The port may be left out if it is the usual one.
final class DeviceAddress extends Equatable {
  const DeviceAddress({required this.host, this.port = defaultTransferPort});

  static final _pattern = RegExp(r'^([A-Za-z0-9.-]+)(?::(\d{1,5}))?$');

  static DeviceAddress? parse(String text) {
    final match = _pattern.firstMatch(text.trim());
    final host = match?[1];
    final port = int.parse(match?[2] ?? '$defaultTransferPort');
    if (host == null || port < 1 || port > 65535) {
      return null;
    }
    final isNumeric = RegExp(r'^[\d.]+$').hasMatch(host);
    if (isNumeric && !_isIPv4(host)) {
      return null;
    }
    return DeviceAddress(host: host, port: port);
  }

  final String host;
  final int port;

  NearbyDevice toDevice() =>
      NearbyDevice(id: toString(), name: host, hosts: [host], port: port);

  @override
  String toString() => port == defaultTransferPort ? host : '$host:$port';

  @override
  List<Object?> get props => [host, port];

  static bool _isIPv4(String host) {
    final parts = host.split('.');
    return parts.length == 4 &&
        parts.every((part) => (int.tryParse(part) ?? 256) < 256);
  }
}
