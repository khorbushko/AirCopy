import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:ac_transfer/testing.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  const self = LocalDevice(
    id: 'sender',
    name: 'Мій Mac',
    platform: DevicePlatform.macos,
  );
  const quick = TransferTimeouts(
    connect: Duration(seconds: 2),
    reveal: Duration(milliseconds: 500),
    approval: Duration(milliseconds: 700),
    idle: Duration(milliseconds: 700),
  );

  late Directory temp;
  late Directory inbox;
  late LanFileTransferService receiver;
  late LanFileTransferService sender;
  late NearbyDevice target;

  Future<void> startReceiver({
    TransferTimeouts timeouts = const TransferTimeouts(),
    String? folder,
  }) async {
    receiver = LanFileTransferService(
      resolveSaveFolder: () async => folder ?? inbox.path,
      timeouts: timeouts,
    );
    target = NearbyDevice(
      id: 'receiver',
      name: 'PC',
      hosts: const ['127.0.0.1'],
      port: await receiver.startReceiving(),
    );
  }

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('ac_transfer');
    inbox = Directory(p.join(temp.path, 'inbox'));
    await inbox.create();
    sender = LanFileTransferService(resolveSaveFolder: () async => temp.path);
    await startReceiver();
  });

  tearDown(() async {
    await receiver.dispose();
    await sender.dispose();
    await temp.delete(recursive: true);
  });

  Future<LocalFile> makeFile(String name, List<int> content) async {
    final file = File(p.join(temp.path, name));
    await file.writeAsBytes(content);
    return LocalFile(path: file.path, name: name, size: content.length);
  }

  OutgoingTransfer sendConfirmed({
    required List<LocalFile> files,
    NearbyDevice? to,
  }) => sender.send(self: self, to: to ?? target, files: files)..confirmCode();

  Uint8List randomBytes(int length) {
    final random = Random(7);
    return Uint8List.fromList(
      List.generate(length, (_) => random.nextInt(256)),
    );
  }

  Iterable<String> inboxNames() =>
      inbox.listSync().map((entry) => p.basename(entry.path));

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  test('sends several files, including an empty one', () async {
    final content = randomBytes(3 * 1024 * 1024 + 17);
    final files = [
      await makeFile('великий файл.bin', content),
      await makeFile('empty.txt', const []),
      await makeFile('note.txt', utf8.encode('привіт')),
    ];
    final arriving = receiver.incoming.first;
    final sending = sendConfirmed(files: files);
    final sent = sending.events.toList();

    final incoming = await arriving;
    expect(incoming.offer.senderName, 'Мій Mac');
    expect(incoming.offer.files.map((file) => file.name), [
      'великий файл.bin',
      'empty.txt',
      'note.txt',
    ]);
    incoming.accept();
    final received = await incoming.events.toList();
    final sentEvents = await sent;

    expect(
      sentEvents.whereType<TransferAwaitingApproval>().single.code,
      incoming.code,
    );
    expect(sentEvents.last, const TransferCompleted());
    final completed = received.last as TransferCompleted;
    expect(completed.savedPaths.map(p.basename), [
      'великий файл.bin',
      'empty.txt',
      'note.txt',
    ]);
    expect(await File(completed.savedPaths.first).readAsBytes(), content);
    expect(inboxNames(), hasLength(3));
  });

  test('a second transfer works after the first one', () async {
    final file = await makeFile('a.txt', [1, 2, 3]);
    receiver.incoming.listen((transfer) => transfer.accept());
    for (var i = 0; i < 2; i++) {
      final sending = sendConfirmed(files: [file]);
      expect(await sending.events.last, const TransferCompleted());
    }
    expect(inboxNames().toSet(), {'a.txt', 'a (1).txt'});
  });

  test('a declined transfer saves nothing', () async {
    receiver.incoming.listen((transfer) => transfer.decline());
    final sending = sendConfirmed(
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.declined),
    );
    expect(inboxNames(), isEmpty);
  });

  test('an unanswered request expires on both sides', () async {
    await receiver.dispose();
    await startReceiver(timeouts: quick);
    final arriving = receiver.incoming.first;
    final sending = sendConfirmed(
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    final incoming = await arriving;
    const expected = TransferFailed(TransferFailure.noAnswer);
    expect(await incoming.events.last, expected);
    expect(await sending.events.last, expected);
  });

  test('sends nothing until the sender confirms the code', () async {
    final arriving = receiver.incoming.first;
    final sending = sender.send(
      self: self,
      to: target,
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    final incoming = await arriving;
    final received = <TransferEvent>[];
    final finished = incoming.events.forEach(received.add);
    incoming.accept();
    await settle();
    expect(received.whereType<TransferRunning>(), isEmpty);
    expect(inboxNames(), isEmpty);

    sending.confirmCode();
    expect(await sending.events.last, const TransferCompleted());
    await finished;
    expect(inboxNames(), ['a.txt']);
  });

  test('an unconfirmed code expires on both sides', () async {
    await receiver.dispose();
    await startReceiver(timeouts: quick);
    final hasty = LanFileTransferService(
      resolveSaveFolder: () async => temp.path,
      timeouts: quick,
    );
    final arriving = receiver.incoming.first;
    final sending = hasty.send(
      self: self,
      to: target,
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    final incoming = await arriving;
    incoming.accept();
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.noAnswer),
    );
    expect(await incoming.events.last, isA<TransferFailed>());
    expect(inboxNames(), isEmpty);
    await hasty.dispose();
  });

  test('a receiver that cancels before the code is confirmed', () async {
    final arriving = receiver.incoming.first;
    final sending = sender.send(
      self: self,
      to: target,
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    final incoming = await arriving;
    incoming.accept();
    await settle();
    incoming.cancel();
    sending.confirmCode();
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.cancelledByPeer),
    );
  });

  test('cancelling before the answer withdraws the request', () async {
    final arriving = receiver.incoming.first;
    final sending = sendConfirmed(
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    final incoming = await arriving;
    sending.cancel();
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.cancelledHere),
    );
    expect(
      await incoming.events.last,
      const TransferFailed(TransferFailure.cancelledByPeer),
    );
  });

  for (final senderCancels in [true, false]) {
    final who = senderCancels ? 'sender' : 'receiver';
    test('the $who can cancel midway and no partial file remains', () async {
      final file = await makeFile('big.bin', Uint8List(150 * 1024 * 1024));
      final arriving = receiver.incoming.first;
      final sending = sendConfirmed(files: [file]);
      final sent = Completer<TransferEvent>();
      sending.events.listen((event) {
        if (event case TransferFailed() || TransferCompleted()) {
          sent.complete(event);
        }
      });
      final incoming = await arriving;
      final received = Completer<TransferEvent>();
      incoming.events.listen((event) {
        if (event is TransferRunning && event.progress.transferredBytes > 0) {
          senderCancels ? sending.cancel() : incoming.cancel();
        }
        if (event case TransferFailed() || TransferCompleted()) {
          received.complete(event);
        }
      });
      incoming.accept();

      const here = TransferFailed(TransferFailure.cancelledHere);
      const peer = TransferFailed(TransferFailure.cancelledByPeer);
      expect(await sent.future, senderCancels ? here : peer);
      expect(await received.future, senderCancels ? peer : here);
      await settle();
      expect(inboxNames(), isEmpty);
    });
  }

  test('a busy receiver turns a second sender away', () async {
    final file = await makeFile('a.txt', [1]);
    final arriving = receiver.incoming.first;
    final first = sendConfirmed(files: [file]);
    final incoming = await arriving;

    final second = sendConfirmed(files: [file]);
    expect(
      await second.events.last,
      const TransferFailed(TransferFailure.busy),
    );
    incoming.accept();
    expect(await first.events.last, const TransferCompleted());
  });

  test('reports an unreachable device', () async {
    await receiver.dispose();
    final sending = sendConfirmed(
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.unreachable),
    );
    await startReceiver();
  });

  test('skips addresses that do not answer', () async {
    receiver.incoming.listen((transfer) => transfer.accept());
    final sending = sendConfirmed(
      to: NearbyDevice(
        id: 'x',
        name: 'PC',
        hosts: const ['no-such-host.invalid', '127.0.0.1'],
        port: target.port,
      ),
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    expect(await sending.events.last, const TransferCompleted());
  });

  test('a file deleted before sending fails on both sides', () async {
    final file = await makeFile('a.txt', [1]);
    final arriving = receiver.incoming.first;
    final sending = sendConfirmed(files: [file]);
    final incoming = await arriving;
    await File(file.path).delete();
    incoming.accept();
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.fileUnreadable),
    );
    expect(
      await incoming.events.last,
      const TransferFailed(TransferFailure.cancelledByPeer),
    );
  });

  test('reports a save folder that cannot be written', () async {
    await receiver.dispose();
    final blocker = await makeFile('blocker', [1]);
    await startReceiver(folder: p.join(blocker.path, 'inside'));
    receiver.incoming.listen((transfer) => transfer.accept());
    final sending = sendConfirmed(
      files: [
        await makeFile('a.txt', [1]),
      ],
    );
    expect(
      await sending.events.last,
      const TransferFailed(TransferFailure.cannotSave),
    );
  });

  test(
    'a large file is streamed, not held in memory',
    () async {
      const size = 150 * 1024 * 1024;
      final source = File(p.join(temp.path, 'large.bin'));
      final output = await source.open(mode: FileMode.writeOnly);
      await output.truncate(size);
      await output.close();
      receiver.incoming.listen((transfer) => transfer.accept());

      final before = ProcessInfo.currentRss;
      var peak = before;
      final sampler = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => peak = max(peak, ProcessInfo.currentRss),
      );
      final sending = sendConfirmed(
        files: [LocalFile(path: source.path, name: 'large.bin', size: size)],
      );
      expect(await sending.events.last, const TransferCompleted());
      sampler.cancel();
      final growth = (peak - before) ~/ (1024 * 1024);
      printOnFailure('memory growth: $growth MB');
      // ignore: avoid_print
      expect(growth, lessThan(75));
      expect(await File(p.join(inbox.path, 'large.bin')).length(), size);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  group('a misbehaving sender', () {
    late HttpClient client;

    setUp(() {
      client = HttpClient(context: SecurityContext(withTrustedRoots: false))
        ..badCertificateCallback = (_, _, _) => true;
    });
    tearDown(() => client.close(force: true));

    Future<(int, Map<String, Object?>)> call(
      String method,
      String path, {
      Object? json,
      List<int>? bytes,
      String? token,
    }) async {
      final request = await client.openUrl(
        method,
        Uri.parse('https://127.0.0.1:${target.port}$path'),
      );
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, token);
      }
      final body = bytes ?? utf8.encode(jsonEncode(json ?? {}));
      request
        ..contentLength = body.length
        ..add(body);
      final response = await request.close();
      final text = await utf8.decodeStream(response);
      return (response.statusCode, jsonDecode(text) as Map<String, Object?>);
    }

    Future<(String, Uint8List)> hello({int size = 3}) async {
      final nonce = PairingCode.createNonce();
      final (status, reply) = await call(
        'POST',
        '/v1/transfers',
        json: {
          'version': 1,
          'name': 'Eve',
          'platform': 'windows',
          'commitment': base64Encode(PairingCode.commitmentFor(nonce)),
          'files': [
            {'name': '../../evil.txt', 'size': size},
          ],
        },
      );
      expect(status, 200);
      return ('/v1/transfers/${reply['id']}', nonce);
    }

    Future<(String, String)> accepted() async {
      receiver.incoming.listen((transfer) => transfer.accept());
      final (path, nonce) = await hello();
      final (_, reply) = await call(
        'POST',
        '$path/reveal',
        json: {'nonce': base64Encode(nonce)},
      );
      return (path, reply['token']! as String);
    }

    test('is never shown when its nonce breaks the commitment', () async {
      var shown = false;
      receiver.incoming.listen((_) => shown = true);
      final (path, _) = await hello();
      final (status, _) = await call(
        'POST',
        '$path/reveal',
        json: {'nonce': base64Encode(PairingCode.createNonce())},
      );
      expect(status, HttpStatus.forbidden);
      expect(shown, isFalse);
    });

    test('cannot upload before approval or with a wrong token', () async {
      final (path, _) = await hello();
      final (early, _) = await call('PUT', '$path/files/0', bytes: [1, 2, 3]);
      expect(early, HttpStatus.unauthorized);
      await call('POST', '$path/cancel');

      final (approved, _) = await accepted();
      final (wrong, _) = await call(
        'PUT',
        '$approved/files/0',
        bytes: [1, 2, 3],
        token: 'guess',
      );
      expect(wrong, HttpStatus.unauthorized);
      expect(inboxNames(), isEmpty);
    });

    test('cannot exceed the offered size or file count', () async {
      final (path, token) = await accepted();
      final (tooBig, _) = await call(
        'PUT',
        '$path/files/0',
        bytes: [1, 2, 3, 4],
        token: token,
      );
      expect(tooBig, HttpStatus.badRequest);
      final (extra, _) = await call(
        'PUT',
        '$path/files/1',
        bytes: [1, 2, 3],
        token: token,
      );
      expect(extra, HttpStatus.conflict);
      expect(inboxNames(), isEmpty);
    });

    test('a checksum mismatch discards the file', () async {
      final (path, token) = await accepted();
      await call('PUT', '$path/files/0', bytes: [1, 2, 3], token: token);
      final (status, _) = await call(
        'POST',
        '$path/files/0/commit',
        json: {
          'sha256': sha256.convert([9]).toString(),
        },
        token: token,
      );
      expect(status, HttpStatus.unprocessableEntity);
      await settle();
      expect(inboxNames(), isEmpty);
    });

    test('cannot escape the save folder', () async {
      final (path, token) = await accepted();
      await call('PUT', '$path/files/0', bytes: [1, 2, 3], token: token);
      final (status, _) = await call(
        'POST',
        '$path/files/0/commit',
        json: {
          'sha256': sha256.convert([1, 2, 3]).toString(),
        },
        token: token,
      );
      expect(status, 200);
      expect(inboxNames(), ['evil.txt']);
    });

    test('malformed requests are rejected', () async {
      expect((await call('POST', '/v1/transfers', bytes: [1])).$1, 400);
      expect((await call('POST', '/v1/transfers', json: {})).$1, 426);
      expect((await call('GET', '/')).$1, 404);
      expect((await call('GET', '/v1/transfers/nope')).$1, 404);
    });

    test('that goes silent frees the receiver', () async {
      await receiver.dispose();
      await startReceiver(timeouts: quick);
      final arriving = receiver.incoming.first;
      final approval = accepted();
      final incoming = await arriving;
      final (path, token) = await approval;

      final stalled = await client.openUrl(
        'PUT',
        Uri.parse('https://127.0.0.1:${target.port}$path/files/0'),
      );
      stalled.headers.set(HttpHeaders.authorizationHeader, token);
      stalled
        ..contentLength = 3
        ..add([1]);
      unawaited(stalled.done.then((_) {}, onError: (_) {}));
      await stalled.flush();

      expect(
        await incoming.events.last,
        const TransferFailed(TransferFailure.connectionLost),
      );
      await settle();
      expect(inboxNames(), isEmpty);
      await hello();
    });
  });

  test('a receiver that vanishes midway is reported', () async {
    final fast = LanFileTransferService(
      resolveSaveFolder: () async => temp.path,
      timeouts: quick,
    );
    final file = await makeFile('big.bin', Uint8List(150 * 1024 * 1024));
    final arriving = receiver.incoming.first;
    final proxy = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final sockets = <Socket>[];
    proxy.listen((inbound) async {
      final outbound = await Socket.connect('127.0.0.1', target.port);
      sockets.addAll([inbound, outbound]);
      unawaited(outbound.addStream(inbound).then((_) {}, onError: (_) {}));
      unawaited(inbound.addStream(outbound).then((_) {}, onError: (_) {}));
    });
    final sending = fast.send(
      self: self,
      to: NearbyDevice(
        id: 'x',
        name: 'PC',
        hosts: const ['127.0.0.1'],
        port: proxy.port,
      ),
      files: [file],
    );
    sending.confirmCode();
    final result = sending.events.last;
    final incoming = await arriving;
    incoming.events.listen((event) async {
      if (event is TransferRunning && event.progress.transferredBytes > 0) {
        await proxy.close();
        for (final socket in sockets) {
          socket.destroy();
        }
      }
    });
    incoming.accept();
    expect(await result, const TransferFailed(TransferFailure.connectionLost));
    await fast.dispose();
  });
}
