import 'package:app/data/connection/salt_generator.dart';
import 'package:app/data/connection/subsonic_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubsonicAuth.token', () {
    // Canonical Subsonic documentation vector:
    // password "sesame", salt "c19b2d" -> md5 "26719a1196d2a940705a59634eb18eab".
    test('matches the known MD5 test vector', () {
      expect(
        SubsonicAuth.token('sesame', 'c19b2d'),
        '26719a1196d2a940705a59634eb18eab',
      );
    });
  });

  group('SecureSaltGenerator', () {
    test('produces a 32-character lowercase hex salt', () {
      final salt = const SecureSaltGenerator().nextSalt();
      expect(salt, hasLength(32));
      expect(salt, matches(RegExp(r'^[0-9a-f]{32}$')));
    });
  });
}
