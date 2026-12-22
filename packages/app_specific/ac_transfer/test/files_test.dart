import 'dart:convert';
import 'dart:io';

import 'package:ac_transfer/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('safeFileName', () {
    final cases = {
      'photo.jpg': 'photo.jpg',
      '../../etc/passwd': 'passwd',
      r'C:\Windows\system.ini': 'system.ini',
      'a/b/': 'file',
      '..': 'file',
      '': 'file',
      'what?.txt': 'what_.txt',
      'line\nbreak.txt': 'line_break.txt',
      'report. . ': 'report',
      'con.txt': '_con.txt',
      'LPT1': '_LPT1',
      'console.txt': 'console.txt',
      '.gitignore': '.gitignore',
      'exe\u202Egpj.scr': 'exe_gpj.scr',
      'звіт за рік.pdf': 'звіт за рік.pdf',
    };
    cases.forEach((input, expected) {
      test('${jsonEncode(input)} becomes "$expected"', () {
        expect(safeFileName(input), expected);
      });
    });

    test('composes letters that macOS stores in two parts', () {
      expect(safeFileName('чаи\u0306 і\u0308жа.txt'), 'ча\u0439 \u0457жа.txt');
    });

    test('shortens long names but keeps the extension', () {
      final name = safeFileName('${'ї' * 400}.docx');
      expect(utf8.encode(name).length, lessThanOrEqualTo(240));
      expect(name, endsWith('.docx'));
    });
  });

  group('FileStore', () {
    late Directory folder;
    late FileStore store;

    setUp(() async {
      folder = await Directory.systemTemp.createTemp('ac_store');
      store = FileStore(resolveFolder: () async => p.join(folder.path, 'in'));
    });
    tearDown(() => folder.delete(recursive: true));

    Future<String> save(String name, String content) async {
      final file = await store.create(name);
      await file.add(utf8.encode(content));
      await file.finish();
      return file.publish();
    }

    test('never overwrites an existing file', () async {
      expect(p.basename(await save('a.tar.gz', '1')), 'a.tar.gz');
      expect(p.basename(await save('a.tar.gz', '2')), 'a.tar (1).gz');
      expect(p.basename(await save('a.tar.gz', '3')), 'a.tar (2).gz');
      expect(
        await File(p.join(folder.path, 'in', 'a.tar.gz')).readAsString(),
        '1',
      );
    });

    test('a discarded file leaves nothing behind', () async {
      final file = await store.create('a.txt');
      await file.add([1, 2, 3]);
      await file.discard();
      expect(Directory(p.join(folder.path, 'in')).listSync(), isEmpty);
    });
  });
}
