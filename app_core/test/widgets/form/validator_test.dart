import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_core/app_core.dart';

class MockL10n implements L10n {
  @override
  final Locale locale = const Locale('en');
  @override
  Future<void> load() async {}
  @override
  String t8(String key, [List<String>? params]) => key;

  @override
  String joinSentences(String first, String second) => '$first $second';
}

void main() {
  late BuildContext ctx;

  setUpAll(() {
    I.registerSingleton<L10n>(MockL10n());
  });

  setUp(() {
    // Create a BuildContext for validators
    ctx = _MockBuildContext();
  });

  tearDown(() {
    // No cleanup needed
  });

  group('email validator', () {
    test('returns null for null input', () {
      final validator = Validators.email(ctx);
      expect(validator(null), isNull);
    });

    test('returns null for empty string', () {
      final validator = Validators.email(ctx);
      expect(validator(''), isNull);
    });

    test('returns null for whitespace-only string', () {
      final validator = Validators.email(ctx);
      expect(validator('   '), isNull);
    });

    test('returns error for invalid email', () {
      final validator = Validators.email(ctx);
      expect(validator('invalid'), isNotNull);
      expect(validator('invalid@'), isNotNull);
      expect(validator('@invalid'), isNotNull);
      expect(validator('invalid@domain'), isNotNull);
    });

    test('returns null for valid email', () {
      final validator = Validators.email(ctx);
      expect(validator('test@example.com'), isNull);
      expect(validator('user.name@example.co.uk'), isNull);
      expect(validator('test+tag@example.com'), isNull);
    });

    test('trims whitespace before validation', () {
      final validator = Validators.email(ctx);
      expect(validator('  test@example.com  '), isNull);
      expect(validator('\t test@example.com \n'), isNull);
    });

    test('returns error for invalid email with whitespace', () {
      final validator = Validators.email(ctx);
      expect(validator('  invalid  '), isNotNull);
    });

    test('returns error for apostrophe in domain', () {
      final validator = Validators.email(ctx);
      // Apostrophes are NOT valid in domain names (even with IDN)
      expect(validator('user@g\'mail.com'), isNotNull);
      expect(validator('kim12242023@g\'mail.com'), isNotNull);
      expect(validator('test@domain\'s.com'), isNotNull);
    });

    test('allows apostrophe in local part', () {
      final validator = Validators.email(ctx);
      // Apostrophes ARE valid in the local part (before @)
      expect(validator('john.o\'hara@example.com'), isNull);
      expect(validator('o\'brien@test.com'), isNull);
    });

    test('returns error for other invalid domain characters', () {
      final validator = Validators.email(ctx);
      expect(validator('user@test domain.com'), isNotNull); // space
      expect(validator('user@test"domain.com'), isNotNull); // quote
      expect(validator('user@test<domain.com'), isNotNull); // bracket
      expect(validator('user@test[domain].com'), isNotNull); // brackets
      expect(validator('user@test,domain.com'), isNotNull); // comma
      expect(validator('user@test;domain.com'), isNotNull); // semicolon
    });

    test('allows UTF-8 international emails', () {
      final validator = Validators.email(ctx);
      // UTF-8 characters are allowed in both local and domain parts
      expect(validator('josé@example.com'), isNull);
      expect(validator('user@münchen.de'), isNull);
      expect(validator('김철수@example.com'), isNull);
    });
  });

  group('url validator', () {
    test('returns null for null input', () {
      final validator = Validators.url(ctx);
      expect(validator(null), isNull);
    });

    test('returns null for empty string', () {
      final validator = Validators.url(ctx);
      expect(validator(''), isNull);
    });

    test('returns null for whitespace-only string', () {
      final validator = Validators.url(ctx);
      expect(validator('   '), isNull);
    });

    test('returns error for invalid url', () {
      final validator = Validators.url(ctx);
      expect(validator('invalid'), isNotNull);
      expect(validator('ftp://example.com'), isNotNull);
      expect(validator('example.com'), isNotNull);
    });

    test('returns null for valid http url', () {
      final validator = Validators.url(ctx);
      expect(validator('http://example.com'), isNull);
      expect(validator('http://www.example.com'), isNull);
      expect(validator('http://example.com/path'), isNull);
      expect(validator('http://example.com/path?query=1'), isNull);
    });

    test('returns null for valid https url', () {
      final validator = Validators.url(ctx);
      expect(validator('https://example.com'), isNull);
      expect(validator('https://www.example.com'), isNull);
      expect(validator('https://example.com/path/to/page'), isNull);
    });

    test('trims whitespace before validation', () {
      final validator = Validators.url(ctx);
      expect(validator('  https://example.com  '), isNull);
      expect(validator('\t https://example.com \n'), isNull);
    });

    test('returns error for invalid url with whitespace', () {
      final validator = Validators.url(ctx);
      expect(validator('  invalid  '), isNotNull);
    });
  });

  group('minLength validator', () {
    test('returns null for null input', () {
      final validator = Validators.minLength(ctx, 5);
      expect(validator(null), isNull);
    });

    test('returns null when min is null', () {
      final validator = Validators.minLength(ctx, null);
      expect(validator('test'), isNull);
    });

    test('returns error for string shorter than min', () {
      final validator = Validators.minLength(ctx, 5);
      expect(validator('abc'), isNotNull);
      expect(validator('abcd'), isNotNull);
    });

    test('returns null for string equal to min', () {
      final validator = Validators.minLength(ctx, 5);
      expect(validator('abcde'), isNull);
    });

    test('returns null for string longer than min', () {
      final validator = Validators.minLength(ctx, 5);
      expect(validator('abcdef'), isNull);
      expect(validator('abcdefghij'), isNull);
    });

    test('checks raw length including whitespace', () {
      final validator = Validators.minLength(ctx, 5);
      expect(validator('   '), isNotNull); // 3 spaces < 5
      expect(validator('     '), isNull); // 5 spaces = 5
      expect(validator('ab  c'), isNull); // 5 chars = 5
    });
  });

  group('maxLength validator', () {
    test('returns null for null input', () {
      final validator = Validators.maxLength(ctx, 5);
      expect(validator(null), isNull);
    });

    test('returns null for string shorter than max', () {
      final validator = Validators.maxLength(ctx, 5);
      expect(validator('abc'), isNull);
      expect(validator('abcd'), isNull);
    });

    test('returns null for string equal to max', () {
      final validator = Validators.maxLength(ctx, 5);
      expect(validator('abcde'), isNull);
    });

    test('returns error for string longer than max', () {
      final validator = Validators.maxLength(ctx, 5);
      expect(validator('abcdef'), isNotNull);
      expect(validator('abcdefghij'), isNotNull);
    });

    test('checks raw length including whitespace', () {
      final validator = Validators.maxLength(ctx, 5);
      expect(validator('     '), isNull); // 5 spaces = 5
      expect(validator('      '), isNotNull); // 6 spaces > 5
      expect(validator('ab  cd'), isNotNull); // 6 chars > 5
    });
  });

  group('minimum and maximum validators in app compositions', () {
    test('postpone dialog validator rejects values beyond input limits', () {
      // Mirrors PostponeDialog: minimum(-MAX_INT_INPUT) + maximum(MAX_INT_INPUT)
      final validator = Validators.compose([
        Validators.minimum(ctx, -MAX_INT_INPUT),
        Validators.maximum(ctx, MAX_INT_INPUT),
      ]);

      // Valid postpone values
      expect(validator(7), isNull);
      expect(validator(-7), isNull);
      expect(validator(0), isNull);
      expect(validator(MAX_INT_INPUT), isNull);
      expect(validator(-MAX_INT_INPUT), isNull);

      // Beyond limits - would corrupt date calculations
      expect(validator(MAX_INT_INPUT + 1), isNotNull);
      expect(validator(-MAX_INT_INPUT - 1), isNotNull);
    });

    test('review limit validator uses stricter MAX_REVIEW_LIMIT', () {
      // Mirrors EditAccountScreen reviewLimit field
      final validator = Validators.maximum(ctx, MAX_REVIEW_LIMIT);

      expect(validator(MAX_REVIEW_LIMIT), isNull);
      // Old limit (MAX_INT_SERVER = 2147483647) would allow this,
      // new limit (999) rejects it
      expect(validator(1000), isNotNull);
    });
  });

  group('validators in composition', () {
    test('email with required works correctly', () {
      final validator = Validators.compose([
        Validators.required<String?>(ctx),
        Validators.email(ctx),
      ]);

      // Null/empty should fail required
      expect(validator(null), isNotNull);
      expect(validator(''), isNotNull);
      expect(validator('   '), isNotNull);

      // Invalid email should fail email validator
      expect(validator('invalid'), isNotNull);

      // Valid email should pass both
      expect(validator('test@example.com'), isNull);
    });

    test('url without required allows null/empty', () {
      final validator = Validators.compose([
        Validators.url(ctx),
        Validators.maxLength(ctx, 100),
      ]);

      // Null/empty should pass (no required validator)
      expect(validator(null), isNull);
      expect(validator(''), isNull);

      // Invalid url should fail
      expect(validator('invalid'), isNotNull);

      // Valid url should pass
      expect(validator('https://example.com'), isNull);
    });

    test('minLength and maxLength work together', () {
      final validator = Validators.compose([
        Validators.minLength(ctx, 3),
        Validators.maxLength(ctx, 10),
      ]);

      // Null should pass (both allow null)
      expect(validator(null), isNull);

      // Too short should fail minLength
      expect(validator('ab'), isNotNull);

      // Too long should fail maxLength
      expect(validator('12345678901'), isNotNull);

      // Within range should pass
      expect(validator('abc'), isNull);
      expect(validator('abcdefghij'), isNull);
    });

    test('email with minLength and maxLength', () {
      final validator = Validators.compose([
        Validators.email(ctx),
        Validators.minLength(ctx, 5),
        Validators.maxLength(ctx, 50),
      ]);

      // Null should pass all
      expect(validator(null), isNull);

      // Valid email within length should pass
      expect(validator('ab@cd.ef'), isNull); // 8 chars, valid email

      // Invalid email should fail
      expect(validator('invalid'), isNotNull);

      // Valid email too long should fail maxLength
      final longEmail = 'verylongemailaddress@verylongdomainname.com';
      if (longEmail.length > 50) {
        expect(validator(longEmail), isNotNull);
      }
    });
  });

  group('edge cases', () {
    test('email with special characters', () {
      final validator = Validators.email(ctx);
      expect(validator('test+tag@example.com'), isNull);
      expect(validator('user.name@example.com'), isNull);
      expect(validator('user_name@example.com'), isNull);
    });

    test('url with complex paths', () {
      final validator = Validators.url(ctx);
      expect(validator('https://example.com/path/to/page?query=1&other=2'), isNull);
      expect(validator('https://example.com:8080/path'), isNull);
      expect(validator('https://sub.domain.example.com/path'), isNull);
    });

    test('empty string vs null behavior', () {
      final emailValidator = Validators.email(ctx);
      final urlValidator = Validators.url(ctx);

      // Both should treat empty string same as null
      expect(emailValidator(null), equals(emailValidator('')));
      expect(urlValidator(null), equals(urlValidator('')));
    });

    test('whitespace variations', () {
      final validator = Validators.email(ctx);

      // Different whitespace should all be treated as empty
      expect(validator(' '), isNull);
      expect(validator('  '), isNull);
      expect(validator('\t'), isNull);
      expect(validator('\n'), isNull);
      expect(validator(' \t \n '), isNull);
    });
  });
}

// Mock BuildContext for testing
class _MockBuildContext extends BuildContext {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
