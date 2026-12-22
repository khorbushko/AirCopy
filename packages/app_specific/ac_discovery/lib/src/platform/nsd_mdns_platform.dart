import 'dart:convert';

import 'package:nsd/nsd.dart' as nsd;

import 'mdns_platform.dart';

final class NsdMdnsPlatform implements MdnsPlatform {
  const NsdMdnsPlatform();

  @override
  Future<MdnsHandle> advertise(MdnsService service) => _guard(() async {
    final registration = await nsd.register(
      nsd.Service(
        name: service.name,
        type: service.type,
        port: service.port,
        txt: {
          for (final MapEntry(:key, :value) in service.txt.entries)
            key: utf8.encode(value),
        },
      ),
    );
    return _Handle(() => nsd.unregister(registration));
  });

  @override
  Future<MdnsHandle> browse(
    String type, {
    required void Function(List<MdnsService> services) onChanged,
  }) => _guard(() async {
    final discovery = await nsd.startDiscovery(type);
    void report() => onChanged([
      for (final service in discovery.services) ?_convert(service),
    ]);
    discovery.addListener(report);
    report();
    return _Handle(() async {
      discovery.removeListener(report);
      await nsd.stopDiscovery(discovery);
    });
  });

  static MdnsService? _convert(nsd.Service service) {
    final nsd.Service(:name, :type, :port) = service;
    if (name == null || type == null || port == null) {
      return null;
    }
    return MdnsService(
      name: name,
      type: type,
      port: port,
      host: service.host,
      txt: {
        for (final MapEntry(:key, :value) in (service.txt ?? {}).entries)
          if (value != null) key: utf8.decode(value, allowMalformed: true),
      },
    );
  }
}

final class _Handle implements MdnsHandle {
  const _Handle(this._stop);

  final Future<void> Function() _stop;

  @override
  Future<void> stop() => _guard(_stop);
}

Future<T> _guard<T>(Future<T> Function() action) async {
  try {
    return await action();
    // The plugin reports ordinary failures, such as missing permissions, as
    // an Error.
    // ignore: avoid_catching_errors
  } on nsd.NsdError catch (error) {
    throw MdnsException(error.toString());
  }
}
