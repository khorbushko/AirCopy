import 'dart:convert';

import 'package:ac_dto/ac_dto.dart';

import 'platform/mdns_platform.dart';

/// Maps a device to its mDNS service and back.
///
/// The service name is the random device id, not the device name: the Windows
/// part of the mDNS plugin cannot handle dots in service names. Addresses are
/// sent along because `.local` names do not resolve on every system.
abstract final class ServiceRecord {
  static const type = '_aircopy._tcp';

  static const _nameKey = 'name';
  static const _platformKey = 'os';
  static const _addressesKey = 'ip';

  /// A TXT entry holds at most 255 bytes, key included.
  static const _maxValueBytes = 240;

  static MdnsService encode(
    LocalDevice device, {
    required int port,
    required List<String> addresses,
  }) => MdnsService(
    name: device.id,
    type: type,
    port: port,
    txt: {
      _nameKey: _truncate(device.name),
      _platformKey: device.platform.name,
      _addressesKey: _joinAddresses(addresses),
    },
  );

  static NearbyDevice? decode(MdnsService service) {
    final name = service.txt[_nameKey]?.trim() ?? '';
    final addresses = (service.txt[_addressesKey] ?? '').split(',');
    final hosts = [
      ...addresses.where((address) => address.isNotEmpty),
      ?service.host,
    ];
    if (name.isEmpty || hosts.isEmpty) {
      return null;
    }
    return NearbyDevice(
      id: service.name,
      name: name,
      platform: DevicePlatform.fromName(service.txt[_platformKey]),
      hosts: hosts,
      port: service.port,
    );
  }

  static String _joinAddresses(List<String> addresses) {
    var joined = '';
    for (final address in addresses) {
      final next = joined.isEmpty ? address : '$joined,$address';
      if (next.length > _maxValueBytes) {
        break;
      }
      joined = next;
    }
    return joined;
  }

  static String _truncate(String text) {
    final result = StringBuffer();
    var used = 0;
    for (final rune in text.runes) {
      final character = String.fromCharCode(rune);
      used += utf8.encode(character).length;
      if (used > _maxValueBytes) {
        break;
      }
      result.write(character);
    }
    return result.toString();
  }
}
