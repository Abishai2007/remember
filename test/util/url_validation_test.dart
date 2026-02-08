import 'package:flutter_test/flutter_test.dart';

void main() {
  group('URL Scheme Validation', () {
    test('Uri.tryParse detects javascript scheme', () {
      final uri = Uri.tryParse('javascript:alert("XSS")');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'javascript');
    });

    test('Uri.tryParse detects data scheme', () {
      final uri = Uri.tryParse('data:text/html,<script>alert("XSS")</script>');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'data');
    });

    test('Uri.tryParse detects file scheme', () {
      final uri = Uri.tryParse('file:///etc/passwd');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'file');
    });

    test('Uri.tryParse detects vbscript scheme', () {
      final uri = Uri.tryParse('vbscript:msgbox("hello")');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'vbscript');
    });

    test('scheme comparison is case-insensitive', () {
      final uri1 = Uri.tryParse('JAVASCRIPT:alert(1)');
      final uri2 = Uri.tryParse('JavaScript:alert(1)');
      final uri3 = Uri.tryParse('javascript:alert(1)');

      expect(uri1!.scheme.toLowerCase(), 'javascript');
      expect(uri2!.scheme.toLowerCase(), 'javascript');
      expect(uri3!.scheme.toLowerCase(), 'javascript');
    });

    test('URLs without scheme return null hasScheme', () {
      final uri = Uri.tryParse('example.com');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, false);
    });

    test('http scheme is detected correctly', () {
      final uri = Uri.tryParse('http://example.com');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'http');
    });

    test('https scheme is detected correctly', () {
      final uri = Uri.tryParse('https://example.com');

      expect(uri, isNotNull);
      expect(uri!.hasScheme, true);
      expect(uri.scheme.toLowerCase(), 'https');
    });
  });

  group('URL Processing', () {
    test('adds https:// to URLs without scheme', () {
      const url = 'example.com';
      final processedUrl = url.startsWith('http://') || url.startsWith('https://')
          ? url
          : 'https://$url';

      expect(processedUrl, 'https://example.com');
    });

    test('preserves http:// scheme', () {
      const url = 'http://example.com';
      final processedUrl = url.startsWith('http://') || url.startsWith('https://')
          ? url
          : 'https://$url';

      expect(processedUrl, 'http://example.com');
    });

    test('preserves https:// scheme', () {
      const url = 'https://example.com';
      final processedUrl = url.startsWith('http://') || url.startsWith('https://')
          ? url
          : 'https://$url';

      expect(processedUrl, 'https://example.com');
    });

    test('trims whitespace from URLs', () {
      const url = '  https://example.com  ';
      final trimmedUrl = url.trim();

      expect(trimmedUrl, 'https://example.com');
    });

    test('handles URL with path', () {
      final uri = Uri.tryParse('https://example.com/path/to/resource');

      expect(uri, isNotNull);
      expect(uri!.scheme, 'https');
      expect(uri.host, 'example.com');
      expect(uri.path, '/path/to/resource');
    });

    test('handles URL with query parameters', () {
      final uri = Uri.tryParse('https://example.com?foo=bar&baz=qux');

      expect(uri, isNotNull);
      expect(uri!.scheme, 'https');
      expect(uri.queryParameters['foo'], 'bar');
      expect(uri.queryParameters['baz'], 'qux');
    });
  });

  group('Security Validation Logic', () {
    bool isUrlSafe(String url) {
      final testUri = Uri.tryParse(url.trim());
      if (testUri != null && testUri.hasScheme) {
        final scheme = testUri.scheme.toLowerCase();
        return scheme == 'http' || scheme == 'https';
      }
      return true; // URLs without scheme will be prefixed with https://
    }

    test('blocks dangerous schemes', () {
      expect(isUrlSafe('javascript:alert(1)'), false);
      expect(isUrlSafe('data:text/html,x'), false);
      expect(isUrlSafe('file:///etc/passwd'), false);
      expect(isUrlSafe('vbscript:msgbox("hi")'), false);
    });

    test('allows safe schemes', () {
      expect(isUrlSafe('http://example.com'), true);
      expect(isUrlSafe('https://example.com'), true);
    });

    test('allows URLs without scheme', () {
      expect(isUrlSafe('example.com'), true);
      expect(isUrlSafe('www.example.com'), true);
    });

    test('handles case-insensitive scheme validation', () {
      expect(isUrlSafe('JAVASCRIPT:alert(1)'), false);
      expect(isUrlSafe('JavaScript:alert(1)'), false);
      expect(isUrlSafe('HTTP://example.com'), true);
      expect(isUrlSafe('HTTPS://example.com'), true);
    });

    test('handles whitespace in URLs', () {
      expect(isUrlSafe('  javascript:alert(1)  '), false);
      expect(isUrlSafe('  https://example.com  '), true);
    });
  });
}
