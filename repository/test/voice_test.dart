import 'package:flutter_test/flutter_test.dart';
import 'package:repository/repository.dart';

void main() {
  group('Voice', () {
    group('equality', () {
      test('voices with same name and idiom are equal regardless of metadata', () {
        final voice1 = Voice(
          name: 'Monica',
          idiom: 'en-US',
          quality: 'enhanced',
          gender: 'female',
          identifier: 'com.apple.voice.Monica',
        );
        final voice2 = Voice(
          name: 'Monica',
          idiom: 'en-US',
          quality: null,
          gender: null,
        );
        expect(voice1, equals(voice2));
      });

      test('voices with different name are not equal', () {
        final voice1 = Voice(name: 'Monica', idiom: 'en-US');
        final voice2 = Voice(name: 'Karen', idiom: 'en-US');
        expect(voice1, isNot(equals(voice2)));
      });

      test('voices with different idiom are not equal', () {
        final voice1 = Voice(name: 'Monica', idiom: 'en-US');
        final voice2 = Voice(name: 'Monica', idiom: 'en-GB');
        expect(voice1, isNot(equals(voice2)));
      });

      test('saved voice matches platform voice with metadata', () {
        // Simulates: user saved voice before update (no metadata)
        // Platform returns voice with full metadata
        final savedVoice = Voice(name: 'es-es-x-eea-network', idiom: 'es-ES');
        final platformVoice = Voice(
          name: 'es-es-x-eea-network',
          idiom: 'es-ES',
          quality: 'normal',
          gender: 'female',
          networkRequired: true,
        );
        expect(savedVoice, equals(platformVoice));
      });
    });

    group('parse', () {
      test('parses old format with only name and idiom', () {
        final voice = Voice.parse('Monica | en-US');
        expect(voice, isNotNull);
        expect(voice!.name, 'Monica');
        expect(voice.idiom, 'en-US');
        expect(voice.quality, isNull);
        expect(voice.gender, isNull);
        expect(voice.identifier, isNull);
      });

      test('parses new format with all fields', () {
        final voice = Voice.parse(
            'Monica | en-US | com.apple.voice.Monica | enhanced | female | true | installed');
        expect(voice, isNotNull);
        expect(voice!.name, 'Monica');
        expect(voice.idiom, 'en-US');
        expect(voice.identifier, 'com.apple.voice.Monica');
        expect(voice.quality, 'enhanced');
        expect(voice.gender, 'female');
        expect(voice.networkRequired, true);
        expect(voice.features, 'installed');
      });

      test('parses format with empty optional fields', () {
        final voice = Voice.parse('Monica | en-US |  |  |  |  | ');
        expect(voice, isNotNull);
        expect(voice!.name, 'Monica');
        expect(voice.idiom, 'en-US');
        expect(voice.identifier, isNull);
        expect(voice.quality, isNull);
      });

      test('returns null for invalid format without separator', () {
        final voice = Voice.parse('Monica en-US');
        expect(voice, isNull);
      });
    });

    group('toString and parse roundtrip', () {
      test('voice survives toString/parse roundtrip', () {
        final original = Voice(
          name: 'Monica',
          idiom: 'en-US',
          identifier: 'com.apple.voice.Monica',
          quality: 'enhanced',
          gender: 'female',
          networkRequired: false,
          features: 'installed',
        );
        final serialized = original.toString();
        final parsed = Voice.parse(serialized);

        expect(parsed, isNotNull);
        expect(parsed!.name, original.name);
        expect(parsed.idiom, original.idiom);
        expect(parsed.identifier, original.identifier);
        expect(parsed.quality, original.quality);
        expect(parsed.gender, original.gender);
        expect(parsed.networkRequired, original.networkRequired);
        expect(parsed.features, original.features);
        // Equality should work
        expect(parsed, equals(original));
      });
    });
  });
}
