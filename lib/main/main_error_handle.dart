part of '../main.dart';

const _enableLogExceptionForAsyncCode = true;
const _errorTag = 'app';

void _runAppWithErrorHandle(Function runner) {
  PlatformDispatcher.instance.onError = _onGlobalPlatformErrorHandle;
  if (_enableLogExceptionForAsyncCode) {
    runZonedGuarded(() async {
      FlutterError.onError = _onGlobalFLErrorHandle;
      runner();
    }, _onGlobalDRTErrorHandle);
  } else {
    FlutterError.onError = _onGlobalFLErrorHandle;
    runner();
  }
}

void _onGlobalFLErrorHandle(FlutterErrorDetails details) {
  AppLogger.e(
    _errorTag,
    'Flutter framework error (${details.library ?? 'unknown library'})',
    error: details.exception,
    stackTrace: details.stack,
  );
}

void _onGlobalDRTErrorHandle(Object error, StackTrace stackTrace) {
  AppLogger.e(
    _errorTag,
    'Uncaught async error',
    error: error,
    stackTrace: stackTrace,
  );
}

bool _onGlobalPlatformErrorHandle(Object error, StackTrace stackTrace) {
  AppLogger.e(
    _errorTag,
    'Uncaught platform error',
    error: error,
    stackTrace: stackTrace,
  );
  return true;
}
