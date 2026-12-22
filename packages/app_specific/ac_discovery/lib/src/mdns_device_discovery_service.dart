import 'dart:async';

import 'package:ac_dto/ac_dto.dart';
import 'package:utils/utils.dart';

import 'local_addresses.dart';
import 'platform/mdns_platform.dart';
import 'platform/nsd_mdns_platform.dart';
import 'service_record.dart';

final class MdnsDeviceDiscoveryService implements DeviceDiscoveryService {
  MdnsDeviceDiscoveryService({
    MdnsPlatform platform = const NsdMdnsPlatform(),
    Future<List<String>> Function() resolveAddresses = localAddresses,
    Duration addressCheckInterval = const Duration(seconds: 10),
  }) : _platform = platform,
       _resolveAddresses = resolveAddresses,
       _addressCheckInterval = addressCheckInterval;

  static const _tag = 'discovery';

  final MdnsPlatform _platform;
  final Future<List<String>> Function() _resolveAddresses;
  final Duration _addressCheckInterval;
  final _changes = StreamController<List<NearbyDevice>>.broadcast();

  List<NearbyDevice> _devices = const [];
  LocalDevice? _self;
  int _port = 0;
  MdnsHandle? _advertisement;
  MdnsHandle? _browsing;
  List<String> _addresses = const [];
  Timer? _addressCheck;

  /// Runs operations one after another, so a rename during startup cannot
  /// leave two advertisements behind.
  Future<void> _queue = Future.value();

  @override
  List<NearbyDevice> get devices => _devices;

  @override
  Stream<List<NearbyDevice>> get devicesChanges => _changes.stream;

  @override
  Future<void> start({required LocalDevice self, required int port}) =>
      _enqueue(() async {
        await _stopAll();
        _self = self;
        _port = port;
        try {
          await _advertise();
          _browsing = await _platform.browse(
            ServiceRecord.type,
            onChanged: _update,
          );
          _addressCheck = Timer.periodic(
            _addressCheckInterval,
            (_) => unawaited(_followNetworkChange()),
          );
        } on MdnsException catch (error) {
          await _stopAll();
          throw DiscoveryException(error.message);
        }
      });

  @override
  Future<void> updateSelf(LocalDevice self) => _enqueue(() async {
    if (self == _self || _browsing == null) {
      return;
    }
    _self = self;
    try {
      await _advertise();
    } on MdnsException catch (error) {
      throw DiscoveryException(error.message);
    }
  });

  @override
  Future<void> stop() => _enqueue(_stopAll);

  @override
  Future<void> dispose() async {
    await stop();
    await _changes.close();
  }

  Future<void> _advertise() async {
    await _stop(_advertisement);
    _advertisement = null;
    _addresses = await _resolveAddresses();
    _advertisement = await _platform.advertise(
      ServiceRecord.encode(_self!, port: _port, addresses: _addresses),
    );
  }

  /// The advertisement contains addresses, so it goes stale when the computer
  /// joins another network.
  Future<void> _followNetworkChange() => _enqueue(() async {
    if (_browsing == null) {
      return;
    }
    final current = await _resolveAddresses();
    if (_advertisement != null &&
        current.length == _addresses.length &&
        current.toSet().containsAll(_addresses)) {
      return;
    }
    try {
      await _advertise();
    } on MdnsException catch (error) {
      AppLogger.w(_tag, 'Could not re-advertise', error: error);
    }
  });

  void _update(List<MdnsService> services) {
    final devices = [
      for (final service in services)
        if (service.name != _self?.id) ?ServiceRecord.decode(service),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _publish(devices);
  }

  void _publish(List<NearbyDevice> devices) {
    _devices = List.unmodifiable(devices);
    if (!_changes.isClosed) {
      _changes.add(_devices);
    }
  }

  Future<void> _stopAll() async {
    _addressCheck?.cancel();
    await _stop(_browsing);
    _browsing = null;
    await _stop(_advertisement);
    _advertisement = null;
    if (_devices.isNotEmpty) {
      _publish(const []);
    }
  }

  Future<void> _stop(MdnsHandle? handle) async {
    try {
      await handle?.stop();
    } on MdnsException catch (error) {
      AppLogger.w(_tag, 'Could not stop mDNS', error: error);
    }
  }

  Future<void> _enqueue(Future<void> Function() action) {
    final result = _queue.then((_) => action());
    _queue = result.then((_) {}, onError: (Object _) {});
    return result;
  }
}
