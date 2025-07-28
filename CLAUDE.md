# CLAUDE.md - AI Memory
> **Remember Me** v6.7.14+1552 | ANR prevention focus (99%+ elimination)

## 🚀 Commands
```bash
flutter run lib/config/main_prod.dart                      # Prod
flutter run lib/config/main_beta.dart --flavor beta        # Beta
flutter analyze && flutter test test/ app_core/test repository/test/
flutter packages pub run build_runner build               # Hive adapters
```

## 🏗️ Architecture
**Triple-layer**: `lib/` (UI+BLoCs) + `repository/` (Data) + `app_core/` (Utils)  
**State**: BLoC + GetIt DI (`I<Service>()`)  
**Data**: Auto-select Hive/HTTP/Replication by auth mode  
**Entities**: VerseEntity, TagEntity, ScoreEntity, AccountEntity

### Key Services
- `BoxManagerService`: Background Hive preloading
- `TtsService`: TTS with circuit breaker
- `TextService`: Heavy processing with yielding
- `ReplicationService`: Offline-first sync

### Auth-Based Repository Selection
```dart
if (auth is AccessLocal) registerRepositoriesLocal();     // Hive
else if (kIsWeb) registerRepositoriesWeb();              // HTTP  
else registerRepositoriesMobile();                       // Replication
```

## 🛡️ ANR Prevention (MANDATORY)

### Triple-Mode Hive
```dart
if (useIsolatedHive) getIsolatedBox<T>();     // 99%+ ANR elimination
else if (useLazyBox) getLazyBox<T>();         // Memory efficient
else getBox<T>();                             // Standard
```

### Essential Patterns
```dart
// Platform channels - ALWAYS use guard
await PlatformChannelGuard.execute('channel', operation, fallback);

// Heavy processing - ALWAYS use isolate  
final result = await compute(heavyFunction, data);

// Large operations - ALWAYS yield
for (int i = 0; i < items.length; i += batchSize) {
  await Future.delayed(Duration.zero); // Yield
}

// Android widgets - ALWAYS timeout + silent
views = withTimeout(8000L) { createViews() }
if (i % 10 == 0) yield()
catch (e) { Log.e(TAG, "Silent fail", e) } // No user messages
```

### Protected Systems
Database (triple-mode), Audio/TTS (circuit breaker), Platform channels (guard), Text processing (yielding), Image processing (isolate), Android widgets (silent+timeout), MainActivity (clean bridge)

## 📁 Key Files
```
lib/config/main_config.dart                    # DI setup
lib/config/anr_prevention_config.dart          # Feature flags
lib/util/platform_channel_guard.dart          # Circuit breaker
repository/lib/src/services/hive_service.dart # Triple-mode Hive
android/.../StackWidgetProvider.kt             # Silent widgets
android/.../MainActivity.kt                    # Clean bridge
```

## 🚨 Rules
**NEVER**: Block main thread >16ms, sync I/O without timeout, large collections without batching, platform channels without fallback, hardcoded user messages in widgets
**ALWAYS**: Use triple-mode repos, PlatformChannelGuard, compute for heavy work, yield in loops, timeout async ops, silent widget failures

## 🧪 Testing
```dart
setUp(() { I.registerSingleton<Settings>(mock); });
tearDown(() => I.reset());
```
Pattern: `box_fab_test.dart` GetIt cleanup, `bloc_test` for BLoCs

## Dependencies
State: `flutter_bloc ^9.0.0`, `get_it ^8.0.3`  
DB: `hive_ce_flutter ^2.2.0`  
Audio: `flutter_tts` (fork), `audio_service ^0.18.13`  
Test: `bloc_test ^10.0.0`, `mocktail ^1.0.0`