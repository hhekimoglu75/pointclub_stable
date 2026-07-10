import 'dart:convert';

import 'package:crypto/crypto.dart';

class PasswordHashService {
  static const _prefix = 'sha256:';
  static const _salt = 'pointclub.v1';

  static String hash(String password) {
    final digest = sha256.convert(utf8.encode('$password::$_salt'));
    return '$_prefix${digest.toString()}';
  }

  static bool verify(String password, String stored) {
    if (stored.isEmpty) return false;
    if (stored.startsWith(_prefix)) {
      return hash(password) == stored;
    }
    return stored == password;
  }

  static bool isHashed(String stored) => stored.startsWith(_prefix);
}
