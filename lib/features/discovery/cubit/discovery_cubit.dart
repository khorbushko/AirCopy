import 'dart:async';
import 'dart:math';

import 'package:ac_dto/ac_dto.dart';
import 'package:aircopy/features/discovery/cubit/device_address.dart';
import 'package:aircopy/features/discovery/cubit/discovery_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:utils/utils.dart';

/// Makes this device reachable and tracks the ones around it.
class DiscoveryCubit extends Cubit<DiscoveryState> {
  DiscoveryCubit({
    required DeviceDiscoveryService discoveryService,
    required FileTransferService transferService,
    required DevicePlatform platform,
    required Future<List<String>> Function() resolveAddresses,
  }) : _discoveryService = discoveryService,
       _transferService = transferService,
       _platform = platform,
       _resolveAddresses = resolveAddresses,
       super(const DiscoveryState()) {
    _devices = _discoveryService.devicesChanges.listen(_showDevices);
  }

  static const _tag = 'discovery';

  final DeviceDiscoveryService _discoveryService;
  final FileTransferService _transferService;
  final DevicePlatform _platform;
  final Future<List<String>> Function() _resolveAddresses;
  late final StreamSubscription<List<NearbyDevice>> _devices;

  Future<void> start({required String deviceName}) async {
    final self =
        state.self?.copyWith(name: deviceName) ??
        LocalDevice(id: _randomId(), name: deviceName, platform: _platform);
    emit(state.copyWith(status: DiscoveryStatus.starting, self: self));

    final int port;
    try {
      port = await _transferService.startReceiving();
    } on Exception catch (error) {
      AppLogger.e(_tag, 'Cannot receive', error: error);
      _emitIfOpen(state.copyWith(status: DiscoveryStatus.offline));
      return;
    }
    await _refreshAddress(port);
    try {
      await _discoveryService.start(self: self, port: port);
      _emitIfOpen(state.copyWith(status: DiscoveryStatus.online));
    } on DiscoveryException catch (error) {
      AppLogger.e(_tag, 'Cannot discover', error: error);
      _emitIfOpen(state.copyWith(status: DiscoveryStatus.hidden));
    }
  }

  Future<void> retry() => start(deviceName: state.self?.name ?? '');

  Future<void> rename(String deviceName) async {
    final self = state.self?.copyWith(name: deviceName);
    if (self == null || self == state.self) {
      return;
    }
    emit(state.copyWith(self: self));
    try {
      await _discoveryService.updateSelf(self);
    } on DiscoveryException catch (error) {
      AppLogger.e(_tag, 'Cannot re-advertise', error: error);
      _emitIfOpen(state.copyWith(status: DiscoveryStatus.hidden));
    }
  }

  /// The address changes with the network, e.g. after moving a laptop.
  Future<void> refreshAddress() async {
    if (state.status == DiscoveryStatus.online ||
        state.status == DiscoveryStatus.hidden) {
      await _refreshAddress(await _transferService.startReceiving());
    }
  }

  @override
  Future<void> close() async {
    await _devices.cancel();
    return super.close();
  }

  Future<void> _refreshAddress(int port) async {
    final addresses = await _resolveAddresses();
    _emitIfOpen(
      state.copyWith(
        address: addresses.isEmpty
            ? ''
            : DeviceAddress(host: addresses.first, port: port).toString(),
      ),
    );
  }

  void _showDevices(List<NearbyDevice> devices) =>
      _emitIfOpen(state.copyWith(devices: devices));

  void _emitIfOpen(DiscoveryState next) {
    if (!isClosed) {
      emit(next);
    }
  }

  static String _randomId() {
    final random = Random.secure();
    return List.generate(
      8,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }
}
