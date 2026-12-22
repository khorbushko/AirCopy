import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:unorm_dart/unorm_dart.dart' as unorm;

/// Turns a name sent by another device into one that is valid on every
/// supported platform and cannot point outside the save folder.
String safeFileName(String name) {
  // macOS may hand out decomposed names ("и" + breve). Windows shows those as
  // two characters, so "й" and "ї" need composing.
  final composed = unorm.nfc(name);
  final base = composed.split(RegExp(r'[/\\]')).last;
  var safe = base
      .replaceAll(_forbidden, '_')
      .replaceAll(_trailingDotsAndSpaces, '')
      .trimLeft();
  if (safe.isEmpty || safe == '.' || safe == '..') {
    return _fallback;
  }
  final stem = safe.split('.').first.trimRight().toUpperCase();
  if (_reservedOnWindows.contains(stem)) {
    safe = '_$safe';
  }
  return _shorten(safe);
}

const _fallback = 'file';

/// Leaves room for a " (n)" suffix within the usual 255-byte limit.
const _maxBytes = 240;

final _forbidden = RegExp(
  '[<>:"|?*\\x00-\\x1F\\x7F\\u200E\\u200F\\u202A-\\u202E\\u2066-\\u2069]',
);
final _trailingDotsAndSpaces = RegExp(r'[. ]+$');
final _reservedOnWindows = {
  'CON',
  'PRN',
  'AUX',
  'NUL',
  for (var i = 1; i <= 9; i++) ...['COM$i', 'LPT$i'],
};

String _shorten(String name) {
  if (utf8.encode(name).length <= _maxBytes) {
    return name;
  }
  var extension = p.extension(name);
  if (utf8.encode(extension).length > _maxBytes ~/ 4) {
    extension = '';
  }
  final budget = _maxBytes - utf8.encode(extension).length;
  final stem = StringBuffer();
  var used = 0;
  for (final rune in name.substring(0, name.length - extension.length).runes) {
    final character = String.fromCharCode(rune);
    used += utf8.encode(character).length;
    if (used > budget) {
      break;
    }
    stem.write(character);
  }
  return '$stem$extension';
}
