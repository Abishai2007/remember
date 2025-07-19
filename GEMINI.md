# Workflow Policy

- Always operate in "plan then act" mode.
- For every task, first analyze the codebase and formulate a step-by-step plan.
- Present this plan in markdown under "Analysis" and "Plan" sections.
- Do not implement or edit files until I reply with explicit approval (e.g., "approved" or "go ahead").

# Tools Policy

- Use your own ai capabilities for localizing the project. No other translation tool is required.
- Run `flutter analyze` before running tests

# Application Overview

This is a cross-platform application built using the Flutter framework, supporting Android, iOS, Web, Windows, macOS, and Linux.

## Key Characteristics:
- **Framework:** Flutter (Dart)
- **Architecture:** Appears to follow a modular structure with separate packages for core logic (`app_core`) and data repository (`repository`).
- **State Management:** Likely uses the BLoC (Business Logic Component) pattern, indicated by the presence of a `blocs` directory within `lib/`.
- **Features:**
    - Multi-platform support.
    - Audio capabilities (text-to-speech, audio assets).
    - Localization (`assets/l10n`).
    - Widget-based UI development.
- **Testing:** Comprehensive testing setup with unit tests (`test/`) and integration tests (`integration_test/`).

## Project Structure Highlights:
- `lib/`: Main application source code, including UI, business logic, and utilities.
- `app_core/`: Likely contains core application logic or shared components.
- `repository/`: Manages data access and persistence.
- `assets/`: Stores static assets like images, audio, and localization files.
- `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`: Platform-specific project files.

## Navigation
- The Remember Me app uses a sophisticated nested navigation system with Flutter Router 2.0, supporting deep linking via https://web.remem.me URLs, shared content integration (text sharing from other apps goes to verse creation), home widget launches via app:// scheme, responsive layouts with authentication-based routing, and authentication-based redirects with destination preservation.
- The app's navigation uses OuterRouterDelegate for top-level auth-based routing and InnerRouterDelegate for section-specific navigation, with path structure like /verses/{id}/study and /collections/{id}.
- NavigationCubit is the central navigation state manager using BLoC pattern, handling shared content integration, propagation streams for cross-component communication, and serving as a singleton dependency injected throughout the app via I<NavigationCubit>().
- NavigationCubit manages app-wide navigation state with go() method for navigation, propagateStream for cross-component communication, automatic shared content handling (text sharing from other apps), and integration with FlashcardBlocs for navigation cancellation when leaving flashcard screens.
- NavigationCubit integrates with authentication flows through OuterRouterDelegate which listens to NavigationCubit state changes and AuthBloc state to determine routing - unauthenticated users accessing protected routes are redirected to login with destination preservation via LoginPath(redirectTo: originalPath).
- Box navigation uses TabBloc to manage switching between NEW/DUE/KNOWN boxes via TabController with 3 tabs, plus a separate ALL box accessible through boxed/unboxed toggle - when isBoxed=true shows tabbed view (NEW/DUE/KNOWN), when isBoxed=false shows unified ALL view.
- Deep linking with box navigation: URLs don't explicitly encode box state (NEW/DUE/KNOWN/ALL) - when navigating to /verses, the app uses TabBloc's current state and account preferences to determine which box to show, with smart box detection for flashcard deep links via HomeFlashcardService.findBoxOfVerse() that searches across all boxes to find which one contains the target verse.
- **Scores Screen Navigation**: The `ScoresScreen` (`/scores` path) can now receive an `initialViewType` parameter of type `ScoreViewType` (day, week, calendar) to set the initial view within its `NewScores` tab. This parameter is passed via a query parameter in the URL (e.g., `/scores?view=calendar`). The `SimpleNavigator` is responsible for extracting this `initialViewType` from the `ScoresPath` and passing it to the `ScoresScreen` constructor. The `NewScores` widget then uses this `initialViewType` to set its internal `_viewType` state, ensuring the correct calendar view is displayed upon navigation.

## Configuration
- For running the app use lib/config/main_prod.dart

## Localization
- Localization files are in JSON format (e.g., `en.json`, `de.json`).

## Testing
- For running all tests run `flutter test test/ app_core/test repository/test/`
- For mocking L10n in tests, refer to the pattern used in box_fab_test.dart as an example.
- Localization files are in JSON format (e.g., `en.json`, `de.json`).