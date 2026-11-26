import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PasswordHasher {
  static const _iterations = 100000;
  static const _saltLength = 16;
  static const _keyLengthInBits = 256;
  static const _format = 'pbkdf2-sha256';

  Future<String> hash(String password) async {
    final salt = List<int>.generate(
      _saltLength,
      (_) => Random.secure().nextInt(256),
    );
    final key = await _deriveKey(password, salt, _iterations);

    return '$_format\$$_iterations\$${base64Url.encode(salt)}\$'
        '${base64Url.encode(key)}';
  }

  Future<bool> verify(String password, String storedHash) async {
    final parts = storedHash.split(r'$');
    if (parts.length != 4 || parts[0] != _format) return false;

    final iterations = int.tryParse(parts[1]);
    if (iterations == null || iterations < 10000 || iterations > 1000000) {
      return false;
    }

    try {
      final salt = base64Url.decode(parts[2]);
      final expectedKey = base64Url.decode(parts[3]);
      final actualKey = await _deriveKey(password, salt, iterations);

      if (expectedKey.length != actualKey.length) return false;

      var difference = 0;
      for (var index = 0; index < expectedKey.length; index++) {
        difference |= expectedKey[index] ^ actualKey[index];
      }
      return difference == 0;
    } on FormatException {
      return false;
    }
  }

  Future<List<int>> _deriveKey(
    String password,
    List<int> salt,
    int iterations,
  ) async {
    final algorithm = Pbkdf2.hmacSha256(
      iterations: iterations,
      bits: _keyLengthInBits,
    );
    final secret = await algorithm.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return secret.extractBytes();
  }
}
