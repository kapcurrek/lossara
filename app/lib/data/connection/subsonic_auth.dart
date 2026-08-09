import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Subsonic/OpenSubsonic token authentication primitive.
///
/// The token is `md5(UTF-8(password + salt))`, sent as `t` alongside the salt
/// `s`. The password itself is never transmitted. See the private integration
/// note for the full request contract.
abstract final class SubsonicAuth {
  /// Computes the auth token for [password] with a per-request [salt].
  static String token(String password, String salt) {
    final bytes = utf8.encode('$password$salt');
    return md5.convert(bytes).toString();
  }
}
