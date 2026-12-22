import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ac_dto/ac_dto.dart';

/// Wire format, version 1. All requests go from the sender to the receiver:
///
/// 1. `POST /v1/transfers`: who is sending what, plus the nonce commitment.
/// 2. `POST /v1/transfers/{id}/reveal`: the nonce. Answered once the receiver
///    accepts or declines. The sender goes on only after its user has confirmed
///    the code too.
/// 3. For every file, in order: `PUT …/files/{index}` with the content, then
///    `POST …/files/{index}/commit` with its SHA-256.
///
/// `POST …/cancel` stops the transfer and `GET …` tells why it stopped. The
/// id is random and only known to both ends, so it also authorises these two.
abstract final class Protocol {
  static const version = 1;
  static const root = 'v1';
  static const transfers = 'transfers';

  static const maxJsonBytes = 1 << 20;
  static const maxFiles = 2000;
  static const maxNameLength = 1024;

  static String transferPath(String id) => '/$root/$transfers/$id';
}

enum SessionStatus {
  active,
  completed,
  declined,
  noAnswer,
  cancelledByReceiver,
  cancelledBySender,
  connectionLost,
  corrupted,
  cannotSave;

  static SessionStatus? fromName(Object? name) =>
      SessionStatus.values.asNameMap()[name];
}

final class ProtocolException implements Exception {
  const ProtocolException(this.message, [this.status = HttpStatus.badRequest]);

  final String message;
  final int status;

  @override
  String toString() => 'ProtocolException($status): $message';
}

final class HelloRequest {
  const HelloRequest({required this.offer, required this.commitment});

  factory HelloRequest.fromJson(Map<String, Object?> json) {
    if (json['version'] != Protocol.version) {
      throw const ProtocolException(
        'Unsupported version',
        HttpStatus.upgradeRequired,
      );
    }
    final files = json['files'];
    if (files is! List || files.isEmpty || files.length > Protocol.maxFiles) {
      throw const ProtocolException('Invalid file list');
    }
    return HelloRequest(
      commitment: readBytes(json, 'commitment'),
      offer: TransferOffer(
        senderName: readName(json, 'name'),
        senderPlatform: DevicePlatform.fromName(json['platform'] as String?),
        files: [for (final file in files) _readFile(file)],
      ),
    );
  }

  final TransferOffer offer;
  final Uint8List commitment;

  Map<String, Object?> toJson() => {
    'version': Protocol.version,
    'name': offer.senderName,
    'platform': offer.senderPlatform.name,
    'commitment': base64Encode(commitment),
    'files': [
      for (final file in offer.files) {'name': file.name, 'size': file.size},
    ],
  };

  static OfferedFile _readFile(Object? json) {
    if (json is! Map<String, Object?>) {
      throw const ProtocolException('Invalid file');
    }
    final size = json['size'];
    if (size is! int || size < 0) {
      throw const ProtocolException('Invalid file size');
    }
    return OfferedFile(name: readName(json, 'name'), size: size);
  }
}

String readName(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String ||
      value.isEmpty ||
      value.length > Protocol.maxNameLength) {
    throw ProtocolException('Invalid $key');
  }
  return value;
}

Uint8List readBytes(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) {
    throw ProtocolException('Missing $key');
  }
  try {
    return base64Decode(value);
  } on FormatException {
    throw ProtocolException('Invalid $key');
  }
}

Future<Map<String, Object?>> readJson(Stream<List<int>> body) async {
  final bytes = BytesBuilder(copy: false);
  await for (final chunk in body) {
    bytes.add(chunk);
    if (bytes.length > Protocol.maxJsonBytes) {
      throw const ProtocolException(
        'Body too large',
        HttpStatus.requestEntityTooLarge,
      );
    }
  }
  try {
    final json = jsonDecode(utf8.decode(bytes.takeBytes()));
    if (json is Map<String, Object?>) {
      return json;
    }
  } on FormatException {
    throw const ProtocolException('Malformed JSON');
  }
  throw const ProtocolException('Expected a JSON object');
}
