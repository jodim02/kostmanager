import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dart:math';
import 'package:crypto/crypto.dart';

/// PBKDF2-HMAC-SHA256, satu blok keluaran 32 byte.
Future<String> passwordHash(String password, [String? existing]) async {
  final random = Random.secure();
  final salt =
      existing?.split(':').first ??
      base64Encode(List.generate(16, (_) => random.nextInt(256)));
  return compute(_derive, [password, salt]);
}

String _derive(List<String> input) {
  final password = input[0];
  final salt = input[1];
  final mac = Hmac(sha256, utf8.encode(password));
  var block = mac.convert([...base64Decode(salt), 0, 0, 0, 1]).bytes;
  final result = List<int>.from(block);
  for (var round = 1; round < 100000; round++) {
    block = mac.convert(block).bytes;
    for (var i = 0; i < result.length; i++) {
      result[i] ^= block[i];
    }
  }
  return '$salt:${base64Encode(result)}';
}
