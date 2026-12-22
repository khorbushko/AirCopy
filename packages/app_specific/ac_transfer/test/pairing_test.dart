import 'dart:typed_data';

import 'package:ac_transfer/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final fingerprint = Uint8List.fromList(List.filled(32, 1));
  final senderNonce = Uint8List.fromList(List.filled(32, 2));
  final receiverNonce = Uint8List.fromList(List.filled(32, 3));

  String derive({Uint8List? receiver, Uint8List? sender, Uint8List? other}) =>
      PairingCode.derive(
        receiverFingerprint: receiver ?? fingerprint,
        senderNonce: sender ?? senderNonce,
        receiverNonce: other ?? receiverNonce,
      );

  group('PairingCode', () {
    test('is six digits and the same for the same inputs', () {
      expect(derive(), matches(RegExp(r'^\d{6}$')));
      expect(derive(), derive());
    });

    test('changes with the certificate and with either nonce', () {
      final changed = Uint8List.fromList(List.filled(32, 9));
      expect(derive(receiver: changed), isNot(derive()));
      expect(derive(sender: changed), isNot(derive()));
      expect(derive(other: changed), isNot(derive()));
    });

    test('a commitment only matches its own nonce', () {
      final commitment = PairingCode.commitmentFor(senderNonce);
      expect(
        PairingCode.matches(nonce: senderNonce, commitment: commitment),
        isTrue,
      );
      expect(
        PairingCode.matches(nonce: receiverNonce, commitment: commitment),
        isFalse,
      );
      expect(
        PairingCode.matches(nonce: senderNonce, commitment: Uint8List(0)),
        isFalse,
      );
    });
  });

  test('a pin rejects any certificate but the first', () {
    final pin = CertificatePin();
    expect(pin.accept([1, 2, 3]), isTrue);
    expect(pin.accept([1, 2, 3]), isTrue);
    expect(pin.accept([1, 2, 4]), isFalse);
    expect(pin.accept([1, 2, 3]), isTrue);
  });

  test('every generated identity is usable and unique', () async {
    final first = await DeviceIdentity.generate();
    final second = await DeviceIdentity.generate();
    expect(first.serverContext, returnsNormally);
    expect(first.fingerprint, hasLength(32));
    expect(first.fingerprint, isNot(second.fingerprint));
  });
}
