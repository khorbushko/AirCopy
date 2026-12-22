import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Operating system features around folders; replaced by a fake in tests.
abstract interface class SystemFolders {
  factory SystemFolders() =>
      Platform.isMacOS ? _MacSystemFolders() : _PlainSystemFolders();

  Future<String> defaultSaveFolder();

  /// Returns a grant that gives access to a folder the user has just picked,
  /// also after a restart.
  Future<String> createGrant(String path);

  /// Returns the folder's current path, or `null` if it is out of reach.
  Future<String?> openGrant(String grant);

  /// Shows a file in Finder or Explorer.
  Future<void> reveal(String path);
}

base class _PlainSystemFolders implements SystemFolders {
  @override
  Future<String> defaultSaveFolder() async {
    final folder =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    return folder.path;
  }

  @override
  Future<String> createGrant(String path) async => path;

  @override
  Future<String?> openGrant(String grant) async =>
      await Directory(grant).exists() ? grant : null;

  @override
  Future<void> reveal(String path) async {
    if (Platform.isWindows) {
      await Process.start('explorer.exe', ['/select,', path]);
    }
  }
}

/// The macOS sandbox forgets picked folders on exit unless the app keeps a
/// security-scoped bookmark. See `FolderAccessChannel` in
/// `macos/Runner/MainFlutterWindow.swift`.
final class _MacSystemFolders extends _PlainSystemFolders {
  static const _channel = MethodChannel('aircopy/folder_access');

  /// The sandbox reports a link inside its container; users know the target.
  @override
  Future<String> defaultSaveFolder() async {
    final path = await super.defaultSaveFolder();
    try {
      return await Directory(path).resolveSymbolicLinks();
    } on FileSystemException {
      return path;
    }
  }

  @override
  Future<String> createGrant(String path) async =>
      (await _channel.invokeMethod<String>('createBookmark', path))!;

  @override
  Future<String?> openGrant(String grant) async {
    try {
      return await _channel.invokeMethod<String>('openBookmark', grant);
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> reveal(String path) =>
      _channel.invokeMethod<void>('reveal', path);
}
