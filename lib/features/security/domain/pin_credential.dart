import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class PinCredential {
  static final RegExp pinPattern = RegExp(r'^\d{4}$');

  final String salt;
  final String hash;

  const PinCredential({required this.salt, required this.hash});

  factory PinCredential.create(String pin) {
    _validatePin(pin);
    final salt = createSalt();
    return PinCredential(salt: salt, hash: hashPin(pin, salt));
  }

  static bool isValidPin(String pin) => pinPattern.hasMatch(pin);

  static String createSalt({Random? random}) {
    final source = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => source.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, String salt) {
    _validatePin(pin);
    final bytes = utf8.encode('$salt:$pin');
    return sha256.convert(bytes).toString();
  }

  bool matches(String pin) => hash == hashPin(pin, salt);

  static void _validatePin(String pin) {
    if (!isValidPin(pin)) {
      throw ArgumentError.value(pin, 'pin', 'PIN must be exactly 4 digits.');
    }
  }
}
