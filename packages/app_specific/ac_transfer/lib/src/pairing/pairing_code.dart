import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Derives the 6-digit code both people compare.
///
/// The sender publishes a hash of its nonce before it learns the receiver's
/// nonce, and reveals the nonce afterwards. Neither side, nor anyone relaying
/// between them with their own certificate, can therefore try out nonces until
/// the two codes match: they get a single one-in-a-million guess.
abstract final class PairingCode {
  static const nonceLength = 32;
  static const digits = 6;

  static final _random = Random.secure();

  static Uint8List createNonce() => Uint8List.fromList(
    List.generate(nonceLength, (_) => _random.nextInt(256)),
  );

  static Uint8List commitmentFor(Uint8List nonce) =>
      Uint8List.fromList(sha256.convert(nonce).bytes);

  static bool matches({
    required Uint8List nonce,
    required Uint8List commitment,
  }) {
    final expected = commitmentFor(nonce);
    if (nonce.length != nonceLength || commitment.length != expected.length) {
      return false;
    }
    var difference = 0;
    for (var i = 0; i < expected.length; i++) {
      difference |= expected[i] ^ commitment[i];
    }
    return difference == 0;
  }

  static String derive({
    required Uint8List receiverFingerprint,
    required Uint8List senderNonce,
    required Uint8List receiverNonce,
  }) {
    final digest = sha256.convert([
      ...utf8.encode('airCopy pairing v1'),
      ...receiverFingerprint,
      ...senderNonce,
      ...receiverNonce,
    ]);
    final value = ByteData.sublistView(
      Uint8List.fromList(digest.bytes),
    ).getUint64(0);
    final code = value.toUnsigned(48) % pow(10, digits).toInt();
    return code.toString().padLeft(digits, '0');
  }
}
