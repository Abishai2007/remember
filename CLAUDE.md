# CLAUDE.md - AI Memory
> **Remember Me** v6.7.14+1552 | ANR prevention focus (99%+ elimination)

## 🚀 Commands
```bash
flutter run lib/config/main_prod.dart                      # Prod
flutter run lib/config/main_beta.dart --flavor beta        # Beta (Android)
flutter run lib/config/main_beta.dart                      # Beta (iOS/Web - no flavor)
flutter run lib/config/main_alpha.dart --flavor alpha      # Alpha (Android)
flutter run lib/config/main_alpha.dart                     # Alpha (iOS/Web - no flavor)
flutter analyze && flutter test test/ app_core/test repository/test/
flutter packages pub run build_runner build               # Hive adapters
```

## 🚀 Deployment Pipelines

### GitLab CI (`.gitlab-ci-alwaysdata.yml`)
- `web_test`: Builds with `--target lib/config/main_alpha.dart` → deploys to test.remem.me
- `web_prod`: Builds with `--target lib/config/main_prod.dart` → deploys to web.remem.me

### Bitrise CI (`bitrise-cd.sh`)
Requires environment variables per workflow:
- **web-test**: `MAIN=main_alpha.dart`, `TARGET=web-test`, `SITE_ID=708906`
- **web-prod**: `MAIN=main_prod.dart`, `TARGET=web-prod`, `SITE_ID=71178`

**⚠️ Critical**: Ensure Bitrise web-test workflow uses `MAIN=main_alpha.dart` (not `main_beta.dart`)

## 🏗️ Architecture
**Triple-layer**: `lib/` (UI+BLoCs) + `repository/` (Data) + `app_core/` (Utils)
**Server**: Django at `/Users/pes/PycharmProjects/rm_replication` (`main/models.py` — Score ordering: `-date, vkey`)
**State**: BLoC + GetIt DI (`I<Service>()`)
**Data**: Auto-select Hive/HTTP/Replication by auth mode
**Entities**: VerseEntity, TagEntity, ScoreEntity, AccountEntity

### Entity Inheritance Hierarchy
```
Entity (base)
  └─ Accountable (adds accountId)
      └─ Subscribable (adds originId, originRefreshed)
          ├─ TagEntity
          └─ VerseEntity (also has wordCount)
```

**Subscribable Fields** (@HiveField 41, 42):
- `originId` (int?): FK to source entity if subscription copy
- `originRefreshed` (int?): Timestamp (ms) of last sync, null = user-customized
- Getters: `isFromSubscription` (originId != null), `isSubscriptionControlled` (originRefreshed != null)

**VerseEntity Fields** (17 total):
- Subscription: `originId`, `originRefreshed` (inherited from Subscribable)
- Metrics: `wordCount` (int, defaultValue: 0) - non-nullable, 0 = not calculated yet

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

### Flashcard Launch Contexts
**Dual-Context System**: Flashcards launch via two different paths with appropriate logic for each context.

**App Launch Context** (`home_flashcard_service.dart`): Simple defaults for direct navigation
```dart
FlashcardLoaded(
  verses: verses, box: box, index: index,
  reverse: false,              // Always primary mode
  inverse: box == VerseBox.KNOWN,  // Only KNOWN is inverse
)
```

**Tile Selection Context** (`selectable_verse_tile.dart`): Complex logic for secondary mode support
```dart
FlashcardLoaded(
  inverse: bloc.box == VerseBox.KNOWN || bloc.box == VerseBox.ALL && inSecondaryMode,
  reverse: bloc.box != VerseBox.KNOWN && bloc.box != VerseBox.ALL && inSecondaryMode,
  discrete: true,              // Immediate review mode
  quizzing: bloc.box != VerseBox.ALL && (bloc.box != VerseBox.KNOWN || !inSecondaryMode),
)
```

## 🛡️ ANR Prevention (MANDATORY)

### LazyBox-First Hive
```dart
if (useLazyBox) getLazyBox<T>();              // Memory efficient, ANR prevention
else getBox<T>();                             // Standard fallback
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
Database (LazyBox-first), Audio/TTS (circuit breaker), Platform channels (guard), Text processing (yielding), Image processing (isolate), Android widgets (silent+timeout), MainActivity (clean bridge)

## 📁 Key Files
```
lib/config/main_config.dart                    # DI setup
lib/config/anr_prevention_config.dart          # Feature flags
lib/util/platform_channel_guard.dart          # Circuit breaker
repository/lib/src/services/hive_service.dart # LazyBox-first Hive
lib/services/home_flashcard_service.dart       # App launch flashcard logic
lib/widgets/box/selectable_verse_tile.dart     # Tile selection flashcard logic
android/.../StackWidgetProvider.kt             # Silent widgets
android/.../MainActivity.kt                    # Clean bridge
```

## 🚨 Rules
**NEVER**: Block main thread >16ms, sync I/O without timeout, large collections without batching, platform channels without fallback, hardcoded user messages in widgets
**ALWAYS**: Use LazyBox repos, PlatformChannelGuard, compute for heavy work, yield in loops, timeout async ops, silent widget failures

## 📝 Git Commits
- **One-line commit messages only** — no multi-line bodies, no "Co-Authored-By" or similar trailers
- Follow existing style: `#issue: Short description`

## 🧪 Testing

### Core Patterns
```dart
setUp(() { I.registerSingleton<Settings>(mock); });
tearDown(() => I.reset());
```

### Testing Strategy
- **Unit Tests**: Service layer business logic (e.g., `score_service_test.dart`)
- **Widget Tests**: Simplified UI components avoiding complex widget trees
- **Integration Tests**: Focus on specific workflows, not entire screens
- **Mock Strategy**: Always mock GetIt dependencies (`Settings`, `L10n`, BLoCs)

### Widget Test Best Practices
```dart
// Avoid testing complex widgets with charts/heavy UI
// Instead, create focused test widgets for specific functionality
Widget createTestWidget() => MaterialApp(
  home: SimplifiedTestComponent(), // Not full screen
);

// Always initialize date formatting for LocalDate usage
setUpAll(() async {
  await initializeDateFormatting();
});
```

### Common Pitfalls
- **RenderFlex overflow**: Complex widgets in tests cause layout issues
- **Missing GetIt deps**: Entity constructors need `Settings.deviceId`
- **Date formatting**: `LocalDate.formatDate()` needs `initializeDateFormatting()`
- **BLoC streams**: Mock with `Stream.empty()` to avoid infinite animations

## Web Platform Notes
**Image Caching**: `CachedNetworkImage` has minimal web support and doesn't cache on web platforms. On web, relies on browser cache with HTTP `Cache-Control` headers. Badge image fade-in on navigation is expected behavior on web due to widget recreation clearing Flutter's image references (browser cache intact but Flutter doesn't reuse it).

**Navigation Reloading**: Collection detail pages intentionally reload on back navigation to refresh verse data after flashcard sessions (verses can be modified/removed). This is necessary for data consistency.

## Deep Linking
See `doc/deep_linking.md`. Key points: domain is `web.remem.me`, alpha flavor (`me.remem.app.test`) is NOT in `assetlinks.json` so deep links don't work for alpha builds.

## Adding a New Language
1. Add locale code to `APP_LOCALES` in `app_core/lib/src/util/const.dart`
2. Add `assets/l10n/{lang}.json` and `assets/l10n/{lang}_books.json`
3. Android: Add `<locale android:name="{lang}"/>` to `android/app/src/main/res/xml/locales_config.xml`
4. iOS: Create `ios/Runner/{lang}.lproj/InfoPlist.strings` with CFBundleDisplayName, NSMicrophoneUsageDescription, NSPhotoLibraryUsageDescription
5. iOS: Add PBXFileReference + PBXVariantGroup child in `ios/Runner.xcodeproj/project.pbxproj`
6. iOS: Add `"{lang}"` to `knownRegions` in `ios/Runner.xcodeproj/project.pbxproj`

## Dependencies
State: `flutter_bloc ^9.0.0`, `get_it ^8.0.3`  
DB: `hive_ce_flutter ^2.2.0`  
Audio: `flutter_tts` (fork), `audio_service ^0.18.13`  
Test: `bloc_test ^10.0.0`, `mocktail ^1.0.0`