import 'dart:async';

/// Calls [onExpired] once when [touch] has not been called for [limit].
final class ActivityWatchdog {
  ActivityWatchdog({
    required Duration limit,
    required void Function() onExpired,
  }) : _limit = limit,
       _onExpired = onExpired {
    _idle.start();
    _timer = Timer.periodic(limit ~/ 10, (_) => _check());
  }

  final Duration _limit;
  final void Function() _onExpired;
  final _idle = Stopwatch();
  late final Timer _timer;

  void touch() => _idle.reset();

  void stop() => _timer.cancel();

  void _check() {
    if (_idle.elapsed >= _limit) {
      stop();
      _onExpired();
    }
  }
}
