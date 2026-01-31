import 'dart:async';
import 'dart:ui';

import 'package:app_core/app_core.dart';
import 'package:just_audio/just_audio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/audio_player_factory.dart';
import 'package:repository/repository.dart';

class MockSettings extends Mock implements Settings {
  @override
  int get deviceId => 1; // Mock deviceId
}

class MockL10n extends Mock implements L10n {
  @override
  String t8(String key, [List<String>? args]) {
    return key; // Mock translation
  }
}

class MockDateService extends Mock implements DateService {}

class MockCurrentAccount extends Mock implements CurrentAccount {
  @override
  int get id => 1; // Add id implementation

  @override
  bool referenceIncluded = true; // Add referenceIncluded implementation

  @override
  TextDirection get langRefDirection => TextDirection.ltr; // Add TextDirection implementation

  @override
  TextDirection get languageDirection => TextDirection.ltr; // Add languageDirection implementation

  @override
  bool get topicPreferred => true; // Add topicPreferred implementation

  @override
  String get font => 'Default'; // Add font implementation

  @override
  Locale get language => const Locale('en'); // Add language implementation to fix the null error

  @override
  Locale get langRef => const Locale('en');
}

/// Fully configurable mock — no hardcoded overrides, so [when()] stubs work.
class ConfigurableMockCurrentAccount extends Mock implements CurrentAccount {}

/// Registers a [CurrentAccount] mock configured from [account].
ConfigurableMockCurrentAccount registerMockCurrentAccount(Account account) {
  final mock = ConfigurableMockCurrentAccount();
  when(() => mock.state).thenReturn(account);
  when(() => mock.language).thenReturn(account.language);
  when(() => mock.langRef).thenReturn(account.langRef);
  when(() => mock.languageDirection).thenReturn(account.languageDirection);
  when(() => mock.langRefDirection).thenReturn(account.langRefDirection);
  when(() => mock.id).thenReturn(account.id);
  when(() => mock.books).thenReturn(account.books);
  when(() => mock.defaultSource).thenReturn(account.defaultSource);
  when(() => mock.font).thenReturn(account.fontType.name);
  I.registerSingleton<CurrentAccount>(mock);
  return mock;
}

// Mock AudioPlayer
class MockAudioPlayer extends Mock implements AudioPlayer {
  final StreamController<PlayerState> _playerStateController =
  StreamController<PlayerState>.broadcast();

  @override
  Stream<PlayerState> get playerStateStream => _playerStateController.stream;

  MockAudioPlayer() {
    when(() => setVolume(any())).thenAnswer((_) async => {});
    when(() => setAsset(any())).thenAnswer((_) async => Duration.zero);
    when(() => play()).thenAnswer((_) async {
      // Simulate completed playback
      completeProcessing();
      return;
    });
    when(() => stop()).thenAnswer((_) async => {});
  }

  void completeProcessing() {
    _playerStateController.add(PlayerState(
      false,
      ProcessingState.completed,
    ));
  }

  @override
  Future<void> dispose() async {
    _playerStateController.close();
    return super.noSuchMethod(Invocation.method(#dispose, []));
  }
}

class MockAudioPlayerFactory extends Mock implements AudioPlayerFactory {
  final MockAudioPlayer mockPlayer;

  MockAudioPlayerFactory(this.mockPlayer);

  @override
  AudioPlayer create() => mockPlayer;
}

class MockSubscriptionUpdatesBloc extends Mock implements SubscriptionUpdatesBloc {}
