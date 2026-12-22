import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Remembers the first certificate it sees and rejects any other afterwards.
final class CertificatePin {
  Uint8List? _fingerprint;

  Uint8List? get fingerprint => _fingerprint;

  bool accept(List<int> certificateDer) {
    final presented = Uint8List.fromList(sha256.convert(certificateDer).bytes);
    final pinned = _fingerprint ??= presented;
    for (var i = 0; i < pinned.length; i++) {
      if (pinned[i] != presented[i]) {
        return false;
      }
    }
    return true;
  }
}
