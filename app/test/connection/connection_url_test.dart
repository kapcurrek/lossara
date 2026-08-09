import 'package:app/data/connection/connection_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ConnectionUrl.normalize', () {
    test('assumes https when no scheme is given', () {
      expect(
        ConnectionUrl.normalize('music.example.com').toString(),
        'https://music.example.com',
      );
    });

    test('strips trailing slashes from the path', () {
      expect(
        ConnectionUrl.normalize('https://music.example.com/').toString(),
        'https://music.example.com',
      );
    });

    test('preserves an explicit http scheme and port', () {
      expect(
        ConnectionUrl.normalize('http://localhost:4533').toString(),
        'http://localhost:4533',
      );
    });

    test('rejects empty or whitespace-only input', () {
      expect(ConnectionUrl.normalize(''), isNull);
      expect(ConnectionUrl.normalize('   '), isNull);
    });

    test('rejects non-http(s) schemes', () {
      expect(ConnectionUrl.normalize('ftp://example.com'), isNull);
    });
  });

  group('ConnectionUrl.requiresInsecureHttpConfirmation', () {
    bool requires(String raw) => ConnectionUrl.requiresInsecureHttpConfirmation(
      ConnectionUrl.normalize(raw)!,
    );

    test('https never requires confirmation', () {
      expect(requires('https://music.example.com'), isFalse);
    });

    test('remote http requires confirmation', () {
      expect(requires('http://music.example.com'), isTrue);
    });

    test('loopback hosts are exempt', () {
      expect(requires('http://localhost:4533'), isFalse);
      expect(requires('http://127.0.0.1:4533'), isFalse);
      expect(
        ConnectionUrl.requiresInsecureHttpConfirmation(
          Uri.parse('http://[::1]:4533'),
        ),
        isFalse,
      );
    });

    test('private RFC1918 IPv4 hosts are exempt', () {
      expect(requires('http://10.0.0.5'), isFalse);
      expect(requires('http://172.16.4.2'), isFalse);
      expect(requires('http://192.168.1.20:4533'), isFalse);
    });

    test('public-range IPv4 still requires confirmation', () {
      expect(requires('http://172.15.0.1'), isTrue);
      expect(requires('http://8.8.8.8'), isTrue);
    });

    test('.local mDNS names are NOT treated as safe', () {
      expect(requires('http://navidrome.local'), isTrue);
    });
  });
}
