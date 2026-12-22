/// mDNS as seen by `MdnsDeviceDiscoveryService`; replaced by a fake in tests.
abstract interface class MdnsPlatform {
  Future<MdnsHandle> advertise(MdnsService service);

  /// Reports the full list of resolved services on every change.
  Future<MdnsHandle> browse(
    String type, {
    required void Function(List<MdnsService> services) onChanged,
  });
}

abstract interface class MdnsHandle {
  Future<void> stop();
}

final class MdnsService {
  const MdnsService({
    required this.name,
    required this.type,
    required this.port,
    this.host,
    this.txt = const {},
  });

  final String name;
  final String type;
  final int port;
  final String? host;
  final Map<String, String> txt;
}

final class MdnsException implements Exception {
  const MdnsException(this.message);

  final String message;

  @override
  String toString() => 'MdnsException: $message';
}
