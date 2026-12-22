import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import 'background_digest.dart';
import 'safe_file_name.dart';

/// Writes received files into the folder chosen by the user.
final class FileStore {
  FileStore({required this.resolveFolder});

  /// Asked for every file, so a folder changed in settings applies at once.
  final Future<String> Function() resolveFolder;

  static final _random = Random.secure();

  Future<PartialFile> create(String offeredName) async {
    final folder = Directory(await resolveFolder());
    await folder.create(recursive: true);
    final suffix = _random.nextInt(1 << 32).toRadixString(16);
    final part = File(p.join(folder.path, '.aircopy-$suffix.part'));
    await part.create(exclusive: true);
    return PartialFile._(
      name: safeFileName(offeredName),
      part: part,
      output: await part.open(mode: FileMode.writeOnly),
      digest: await BackgroundDigest.start(),
    );
  }
}

/// A file being received. It only appears under its real name once [publish]
/// is called.
final class PartialFile {
  PartialFile._({
    required this.name,
    required File part,
    required RandomAccessFile output,
    required BackgroundDigest digest,
  }) : _part = part,
       _output = output,
       _digest = digest;

  static const _blockSize = 1 << 20;

  final String name;
  final File _part;
  final RandomAccessFile _output;
  final BackgroundDigest _digest;
  final _buffer = BytesBuilder(copy: false);

  int _length = 0;
  bool _closed = false;

  int get length => _length;

  Future<void> add(List<int> chunk) async {
    _length += chunk.length;
    _buffer.add(chunk);
    if (_buffer.length >= _blockSize) {
      await _writeBlock();
    }
  }

  /// Finishes writing and returns the SHA-256 of everything
  /// received, or `null` if the file was discarded meanwhile.
  Future<String?> finish() async {
    await _writeBlock();
    await _output.flush();
    await _closeOutput();
    return _digest.close();
  }

  /// Moves the file to its real name, next to any existing file with that
  /// name, and returns the resulting path.
  Future<String> publish() async {
    final target = await _claimFreeName();
    await _part.rename(target.path);
    return target.path;
  }

  Future<void> discard() async {
    _digest.dispose();
    try {
      await _closeOutput();
      if (await _part.exists()) {
        await _part.delete();
      }
    } on FileSystemException {
      // Nothing more can be done, e.g. when the drive was removed.
      return;
    }
  }

  Future<void> _writeBlock() async {
    final block = _buffer.takeBytes();
    await _digest.add(block);
    await _output.writeFrom(block);
  }

  Future<void> _closeOutput() async {
    if (_closed) {
      return;
    }
    _closed = true;
    await _output.close();
  }

  Future<File> _claimFreeName() async {
    final folder = _part.parent.path;
    final extension = p.extension(name);
    final stem = p.basenameWithoutExtension(name);
    for (var copy = 0; ; copy++) {
      final candidate = File(
        p.join(folder, copy == 0 ? name : '$stem ($copy)$extension'),
      );
      if (await FileSystemEntity.type(candidate.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        continue;
      }
      try {
        await candidate.create(exclusive: true);
        return candidate;
      } on PathExistsException {
        continue;
      }
    }
  }
}
