/// Pure URL normalization and safety checks for the connection form.
///
/// No network, no I/O — just deterministic string logic so it can be unit
/// tested in isolation. This is the single owner of "is this a valid server
/// URL" and "is this an unencrypted remote URL" decisions.
abstract final class ConnectionUrl {
  /// Normalizes raw user input into an absolute http/https base [Uri].
  ///
  /// - Trims surrounding whitespace.
  /// - Assumes `https://` when the user omits a scheme.
  /// - Rejects empty input, non-http(s) schemes, and hostless URLs.
  /// - Strips trailing slashes from the path so the base is stable.
  ///
  /// Returns `null` when the input cannot be a valid server URL.
  static Uri? normalize(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final withScheme = trimmed.contains('://') ? trimmed : 'https://$trimmed';
    final uri = Uri.tryParse(withScheme);
    if (uri == null) return null;
    if (uri.scheme != 'http' && uri.scheme != 'https') return null;
    if (uri.host.isEmpty) return null;

    final path = uri.path.replaceAll(RegExp(r'/+$'), '');
    return uri.replace(path: path);
  }

  /// Whether connecting to [uri] would send credentials over unencrypted
  /// HTTP to a non-local host, and therefore needs explicit user confirmation.
  ///
  /// Exempt (no confirmation): `localhost`, `127.0.0.1`, `::1`, and literal
  /// RFC 1918 private IPv4 addresses. `*.local` mDNS names are NOT treated as
  /// safe — they can resolve to arbitrary hosts on the network.
  static bool requiresInsecureHttpConfirmation(Uri uri) {
    if (uri.scheme != 'http') return false;
    return !_isTrustedLocalHost(uri.host);
  }

  static bool _isTrustedLocalHost(String host) {
    final normalized = host.toLowerCase();
    if (normalized == 'localhost' ||
        normalized == '127.0.0.1' ||
        normalized == '::1') {
      return true;
    }
    return _isPrivateIpv4(normalized);
  }

  static bool _isPrivateIpv4(String host) {
    final parts = host.split('.');
    if (parts.length != 4) return false;

    final octets = <int>[];
    for (final part in parts) {
      final value = int.tryParse(part);
      if (value == null || value < 0 || value > 255) return false;
      octets.add(value);
    }

    final first = octets[0];
    final second = octets[1];
    if (first == 10) return true;
    if (first == 172 && second >= 16 && second <= 31) return true;
    if (first == 192 && second == 168) return true;
    return false;
  }
}
