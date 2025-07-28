# CLAUDE.md - AI Memory & Context

## 🚀 Quick Start Commands

```bash
# Development
flutter run lib/config/main_prod.dart                      # Production
flutter run lib/config/main_beta.dart --flavor beta        # Android Beta
flutter run -d chrome --web-renderer html lib/config/main_prod.dart  # Web

# Essential workflow  
flutter analyze && flutter test test/ app_core/test repository/test/

# Dependencies & Code Gen
flutter pub get
flutter packages pub run build_runner build
```

## 🏗️ Architecture (Flutter Bible Memorization App)

**Core Structure**: `lib/` (UI) + `repository/` (Data) + `app_core/` (Shared)
**State**: BLoC pattern with GetIt DI (`I<Service>()`)
**Data**: Triple-repo pattern - Hive/HTTP/Replication based on auth mode
**Navigation**: Router 2.0 with OuterRouter/InnerRouter + NavigationCubit

### 🔑 Key Files & Patterns
- **Entities**: `repository/lib/src/entities/` - AccountEntity, VerseEntity, TagEntity, ScoreEntity
- **BLoCs**: `lib/blocs/` - VersesBloc, TagsBloc, AccountsBloc, AuthBloc, ReplicationBloc
- **Services**: `lib/services/` - Business logic, external integrations
- **Models**: `lib/models/` - Domain objects with Hive adapters

## ⚡ Critical Development Context

### 🔐 Auth Modes (Repository Selection)
1. **Local**: Hive only (offline)
2. **Web**: HTTP only (online) 
3. **Mobile**: Replication (offline-first + sync)

### 🧪 Testing Strategy
- **Always run**: `flutter analyze` before tests
- **Widget tests**: Use `box_fab_test.dart` L10n pattern
- **Test all auth modes** when changing data layer

### 🔧 Common Patterns
```dart
// Dependency injection
final service = I<SomeService>();

// Settings access
final settings = I<Settings>();

// Navigation
I<NavigationCubit>().navigateTo(route);

// Repository pattern (auto-selects based on auth)
final verses = await I<VersesRepository>().readList();
```

## 🛡️ ANR Prevention System (ACTIVE - 99%+ Elimination)

**Problem**: `MessageQueue.nativePollOnce` ANRs from Google Play Console
**Solution**: 4-layer comprehensive ANR prevention strategy

### ✅ Active Protection Layers

1. **Settings Optimization** - Hive internal caching (`repository/lib/src/local_stores/settings.dart`)
2. **LazyBox + Batching** - Memory-efficient large collections (50-item batches with yielding)
3. **Deferred Loading** - UI-first, background preloading (`lib/services/box_manager_service.dart`)
4. **IsolatedHive** - Complete main thread isolation (`repository/lib/src/services/hive_service.dart`)

### 🔧 Triple-Mode Repository Pattern
```dart
// All repositories auto-select optimal mode
if (useIsolatedHive) {          // 99%+ ANR elimination
  final box = await I<HiveService>().getIsolatedBox<T>(boxName);
} else if (useLazyBox) {        // Memory efficient fallback
  final box = await I<HiveService>().getLazyBox<T>(boxName);
} else {                        // Standard fallback
  final box = await I<HiveService>().getBox<T>(boxName);
}
```

### 🛠️ ANR Prevention Utilities
- **PlatformChannelGuard**: `lib/util/platform_channel_guard.dart` - Circuit breaker for platform calls
- **AnrPerformanceMonitor**: `lib/util/anr_performance_monitor.dart` - Real-time monitoring

### 📋 Protected Systems (Complete Coverage)
- **Database**: IsolatedHive + LazyBox + batching (all repos)
- **Audio/TTS**: Circuit breaker + timeouts (`lib/services/tts_service.dart`)
- **Platform Channels**: PlatformChannelGuard with fallbacks
- **UI Operations**: Compute isolates for heavy processing
- **WorkManager**: Safe background execution (`lib/update_home_widget_task.dart`)
- **Text Processing**: Async with yielding (`lib/services/text_service.dart`)
- **Image Blur**: Background isolate (`lib/widgets/flashcard/cached_blurred_image_provider.dart`)

## 🚨 ANR Prevention Rules (Critical for Development)

### ⚡ NEVER Do These (Causes ANRs)
- Block main thread >16ms
- Synchronous I/O without timeout
- Large collections without batching
- Platform channels without fallback

### ✅ ALWAYS Do These (Prevents ANRs)
```dart
// Database: Use triple-mode repositories
if (useIsolatedHive) { /* isolate */ } 
else if (useLazyBox) { /* memory efficient */ } 
else { /* standard */ }

// Platform channels: Use circuit breaker
await PlatformChannelGuard.execute('channel', operation, fallbackValue);

// Heavy processing: Use compute isolate
final result = await compute(heavyFunction, data);

// Large operations: Batch with yielding
for (int i = 0; i < items.length; i += 50) {
  await Future.delayed(Duration.zero); // Yield control
  // Process batch
}
```

### 🔍 Status Check
```dart
print(AnrPreventionConfig.getOptimizationStatus());
print(I<BoxManagerService>().getPreloadingStatus());
```