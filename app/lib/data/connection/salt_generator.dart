import 'dart:math';

/// Produces a fresh, query-safe salt for a single Subsonic REST request.
///
/// Abstracted so production uses [Random.secure] while tests inject a
/// deterministic fake — the salt must never be asserted probabilistically.
abstract interface class SaltGenerator {
  /// Returns a new salt. Callers MUST request one per request, never reuse.
  String nextSalt();
}

/// Cryptographically secure salt generator: 16 random bytes, hex-encoded to a
/// 32-character string that is safe to place directly in a query parameter.
class SecureSaltGenerator implements SaltGenerator {
  const SecureSaltGenerator();

  static const int _byteLength = 16;

  @override
  String nextSalt() {
    final random = Random.secure();
    final buffer = StringBuffer();
    for (var i = 0; i < _byteLength; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
