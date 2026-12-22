import 'dart:async';
import 'dart:io';

/// Returns the first of [hosts] that answers on [port], or `null`.
///
/// Computers often have several addresses and only some of them work from here.
Future<String?> findReachableHost(
  List<String> hosts,
  int port, {
  required Duration timeout,
}) async {
  final candidates = await _withoutOwnAddresses(hosts);
  if (candidates.isEmpty) {
    return null;
  }
  final winner = Completer<String?>();
  var pending = candidates.length;
  for (final host in candidates) {
    unawaited(
      _answers(host, port, timeout).then((answers) {
        pending--;
        if (winner.isCompleted) {
          return;
        }
        if (answers) {
          winner.complete(host);
        } else if (pending == 0) {
          winner.complete(null);
        }
      }),
    );
  }
  return winner.future;
}

/// Virtual adapters (Docker, WSL, VMs) reuse the same address on many
/// computers, and dialling it would reach this computer instead.
Future<List<String>> _withoutOwnAddresses(List<String> hosts) async {
  final own = {
    for (final interface in await NetworkInterface.list())
      for (final address in interface.addresses) address.address,
  };
  final others = hosts.where((host) => !own.contains(host)).toList();
  return others.isEmpty ? hosts : others;
}

Future<bool> _answers(String host, int port, Duration timeout) async {
  try {
    final socket = await Socket.connect(host, port, timeout: timeout);
    socket.destroy();
    return true;
  } on IOException {
    return false;
  }
}
