import 'package:crypto/crypto.dart';

final class DigestSink {
  DigestSink() {
    _input = sha256.startChunkedConversion(_output);
  }

  final _output = _SingleDigestSink();
  late final Sink<List<int>> _input;

  void add(List<int> chunk) => _input.add(chunk);

  Digest close() {
    _input.close();
    return _output.value!;
  }
}

final class _SingleDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
