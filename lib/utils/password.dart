import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// เก็บรหัสผ่านแบบ "salt$sha256(salt:password)" ไม่เก็บรหัสผ่านจริงลงฐานข้อมูล
String hashPassword(String password, {String? salt}) {
  salt ??= _randomSalt();
  final digest = sha256.convert(utf8.encode('$salt:$password')).toString();
  return '$salt\$$digest';
}

bool verifyPassword(String password, String stored) {
  final i = stored.indexOf(r'$');
  if (i <= 0) return false;
  return hashPassword(password, salt: stored.substring(0, i)) == stored;
}

String _randomSalt() {
  final r = Random.secure();
  return base64Url.encode(List<int>.generate(12, (_) => r.nextInt(256)));
}
