# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Essential Commands

### Development
- **Run the app**: `flutter run lib/config/main_prod.dart` (or `main_beta.dart` for beta)
- **Run for Android with flavor**: `flutter run lib/config/main_beta.dart --flavor beta`
- **Run web**: `flutter run -d chrome --web-renderer html lib/config/main_prod.dart`
- **Build web**: `flutter build web --web-renderer canvaskit`

### Testing & Analysis
- **Analyze code**: `flutter analyze` (run before tests)
- **Run all tests**: `flutter test test/ app_core/test repository/test/`
- **Run specific tests**: `flutter test test/[specific_test_file]`
- **Generate code**: `flutter packages pub run build_runner build`

### Project Setup
- **Get dependencies**: `flutter pub get`
- **Generate launcher icons**: `flutter pub run flutter_launcher_icons:main`

## Architecture Overview

This is a multi-platform Flutter Bible memorization app with a sophisticated modular architecture:

### Core Modules
- **Main App** (`lib/`): UI, navigation, business logic, widgets
- **Repository** (`repository/`): Data persistence, entities, repositories (Hive, HTTP, Replication)
- **App Core** (`app_core/`): Shared utilities, models, services, widgets

### State Management
- **BLoC Pattern**: Comprehensive state management using flutter_bloc
- **Dependency Injection**: GetIt (`I` singleton) for service location
- **Key BLoCs**: VersesBloc, TagsBloc, AccountsBloc, NavigationCubit, AuthBloc, ReplicationBloc

### Navigation System
- **Flutter Router 2.0**: Nested navigation with OuterRouterDelegate/InnerRouterDelegate
- **Deep Linking**: Supports https://web.remem.me URLs and app:// schemes
- **Authentication-based Routing**: OuterRouterDelegate handles auth redirects
- **Navigation Management**: NavigationCubit centralizes navigation state

### Data Layer
- **Multi-Repository Pattern**: Hive (local), HTTP (web), Replication (mobile)
- **Authentication-based Repository Selection**: Different repos based on auth state
- **Entities**: AccountEntity, VerseEntity, TagEntity, ScoreEntity
- **Models**: Verse, Tag, Account, Score with Hive adapters

### Key Features
- **Multi-platform**: Android, iOS, Web, Windows, macOS, Linux
- **Audio**: Text-to-speech, audio recording, playback service
- **Localization**: JSON-based i18n in `assets/l10n/`
- **Home Widgets**: Android widget integration
- **Replication**: Offline-first with sync capabilities

## Development Patterns

### File Organization
- **Screens**: `lib/screens/` - Full-page widgets
- **Widgets**: `lib/widgets/` - Reusable UI components organized by feature
- **Services**: `lib/services/` - Business logic and external integrations
- **Models**: `lib/models/` - Data models and domain objects
- **BLoCs**: `lib/blocs/` - State management organized by feature

### Testing Patterns
- **Unit Tests**: Focus on BLoCs, services, and utilities
- **Widget Tests**: Use `box_fab_test.dart` pattern for L10n mocking
- **Integration Tests**: Full app flows in `integration_test/`

### Configuration Management
- **Settings**: Hive-based persistent settings via `I<Settings>()`
- **Flavors**: Beta/Production configurations in `lib/config/`
- **Platform-specific**: Conditional logic using `kIsWeb`, `Platform.isAndroid`

## Important Notes

### Authentication Flow
The app supports three auth modes:
1. **Local**: Hive repositories only
2. **Web**: HTTP repositories only  
3. **Mobile**: Replication repositories with sync

### Navigation Context
- Use `NavigationCubit` for app-wide navigation
- Box navigation uses TabBloc for NEW/DUE/KNOWN/ALL filtering
- Deep links automatically resolve to appropriate box contexts

### Replication System
- Mobile apps use ReplicationBloc for offline-first sync
- Repositories automatically queue updates via `onUpdate()` callbacks
- Replicators handle entity synchronization between local and remote

### Development Workflow
1. Always run `flutter analyze` before testing
2. Use the existing BLoC patterns for state management
3. Follow the modular structure - don't mix concerns across modules
4. Test across all three repository modes when making data changes