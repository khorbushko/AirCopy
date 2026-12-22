import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:basic_utils/basic_utils.dart';
import 'package:crypto/crypto.dart';

/// Self-signed TLS certificate of this device. Lives in memory only: there are
/// no remembered devices, so nothing needs to recognise it after a restart.
final class DeviceIdentity {
  DeviceIdentity._({
    required this.certificatePem,
    required this.privateKeyPem,
    required this.fingerprint,
  });

  static const _maxAttempts = 5;
  static const _validDays = 365;

  final String certificatePem;
  final String privateKeyPem;

  /// SHA-256 of the DER certificate.
  final Uint8List fingerprint;

  static Future<DeviceIdentity> generate() => Isolate.run(_generate);

  SecurityContext serverContext() => _contextFor(certificatePem, privateKeyPem);

  static DeviceIdentity _generate() {
    for (var attempt = 1; ; attempt++) {
      final keys = CryptoUtils.generateEcKeyPair();
      final privateKey = keys.privateKey as ECPrivateKey;
      final csr = X509Utils.generateEccCsrPem(
        const {'CN': 'airCopy'},
        privateKey,
        keys.publicKey as ECPublicKey,
      );
      final certificatePem = X509Utils.generateSelfSignedCertificate(
        privateKey,
        csr,
        _validDays,
      );
      final privateKeyPem = CryptoUtils.encodeEcPrivateKeyToPem(privateKey);
      try {
        _contextFor(certificatePem, privateKeyPem);
      } on TlsException {
        // basic_utils drops leading zero bytes of the key, which the TLS stack
        // may refuse. It affects about 1 key in 256.
        if (attempt == _maxAttempts) {
          rethrow;
        }
        continue;
      }
      return DeviceIdentity._(
        certificatePem: certificatePem,
        privateKeyPem: privateKeyPem,
        fingerprint: Uint8List.fromList(
          sha256
              .convert(CryptoUtils.getBytesFromPEMString(certificatePem))
              .bytes,
        ),
      );
    }
  }

  static SecurityContext _contextFor(String certificate, String privateKey) =>
      SecurityContext(withTrustedRoots: false)
        ..useCertificateChainBytes(utf8.encode(certificate))
        ..usePrivateKeyBytes(utf8.encode(privateKey));
}
