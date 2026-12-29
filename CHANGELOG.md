# Changelog

All notable changes to this project are documented in this file.

## 2026-12-29

- Raised Dart SDK constraint to ^3.14.4 and refreshed Pub dependencies (`dart pub upgrade --major-versions`); notable majors include `cupertino_icons` ^2.0.0 where applicable.
- Regenerated or synced README **Stack** tables with `pubspec.yaml` and Android/iOS toolchain (Gradle, AGP, Kotlin, **NDK**, **compileSdk / targetSdk**, JVM).
- Normalized `test/` formatting (extra blank lines removed, `dart format test/`).
- Commit: :arrow_up: Updated Flutter SDK and synced README stack tables.

## 2026-12-13

- Aligned root `.gitignore` with the Flutter `test_version` baseline (`/coverage/`, `.widget_preview/`, and current Flutter/Dart ignore rules).
- Commit: :memo: Aligned .gitignore with Flutter test_version baseline.

- Migrated unit tests from Mockito to Mocktail; removed generated mocks, `build_runner` from the test workflow, and `*.mocks.dart` files.
- Fixed Mocktail matchers and verification patterns where needed; validated `dart analyze` and `flutter test --coverage` across migrated suites.
- Expanded unit tests on selected apps to improve line coverage (repositories, use cases, and models).
- Commit: :test_tube: Migrated unit tests from Mockito to Mocktail and expanded coverage.

- Removed redundant imports in unit tests so `flutter analyze` passes on CI.
- Commit: :wrench: Removed redundant test imports for flutter analyze.

## 2026-12-12

- Aligned with Flutter 3.50 stable / Dart ^3.14.3 (test_version baseline); JDK 25 unchanged.
- Commit: :arrow_up: Align build toolchain and dependencies with Flutter 3.14 baseline.
  - Bumped Gradle Wrapper to 9.9.4; upgraded Pub dependencies (including material_ui ^1.13.0).
- Commit: :wrench: Updated Android build configuration.
  - Use flutter.compileSdkVersion and flutter.ndkVersion in app build.gradle.kts (AGP 9.3.1, Kotlin 2.4.20).


## 2026-11-22

- Linux CI E2E runs under xvfb-run for headless GitHub Actions runners.

- Commit: Added Linux E2E integration tests and updated CI for desktop E2E.
  - integration_test smoke flow and Linux desktop target in CI.
- Commit: Use material_ui in integration_test to fix Flutter analyze deprecation.
  - Replaced legacy material.dart imports in integration tests for current Flutter stable analyze.

## 2026-11-14

- Commit: Updated toolchain to Dart SDK ^3.14.0, Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20.
  - Migrated Material imports to material_ui and upgraded dependencies to their latest major versions.

## 2026-11-01

- Commit: Updated Dart SDK to ^3.13.7 and documented Gradle 9.3.1.
  - Aligned the Dart SDK constraint with the test_version reference and updated the README stack table with the Gradle version.

## 2026-10-10

- Commit: Updated Flutter SDK and dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-09-19

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-09-12

- Commit: Standardized README License section.
  - Improved the project documentation and clarified how the project is used or maintained.
- Commit: Updated project documentation.
  - Improved the project documentation and clarified how the project is used or maintained.

## 2026-09-07

- Commit: Fixed flutter analyze issues and updated CI checkout to Node 24.
  - Improved automated build, analysis, testing, or delivery checks for the project.
- Commit: Re-enabled flutter analyze in CI, propagated ResultPattern and added clean arch tests.
  - Improved automated build, analysis, testing, or delivery checks for the project.

## 2026-08-30

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-08-22

- Commit: Use == instead of identical in emitState.
  - Applied the change described by this commit and integrated it into the project history.
- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-08-16

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.
- Commit: Updated CI build system.
  - Improved automated build, analysis, testing, or delivery checks for the project.
- Commit: Updated dependencies and native folders.
  - Refreshed dependency versions and related build configuration to keep the project current.
- Commit: Updated CI build system and Android build configuration.
  - Improved automated build, analysis, testing, or delivery checks for the project.

## 2026-06-21

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-06-07

- Commit: Updated dependencies and native folders.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-05-24

- Commit: Updated dependencies and update StatePattern.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-05-09

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-04-11

- Commit: Added feature state management.
  - Introduced or expanded the functionality described by this commit.

## 2026-03-29

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-03-22

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-03-15

- Commit: Added feature new approaches and code improvements.
  - Corrected behavior and improved implementation quality in the affected area.

## 2026-03-08

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2026-01-25

- Commit: Improvements and fixes.
  - Corrected behavior and improved implementation quality in the affected area.

## 2026-01-17

- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2025-12-13

- Commit: Fixed flutter version.
  - Corrected behavior and improved implementation quality in the affected area.
- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2025-12-07

- Commit: Removed build apk from github actions.
  - Applied the change described by this commit and integrated it into the project history.
- Commit: Updated dependencies.
  - Refreshed dependency versions and related build configuration to keep the project current.

## 2025-11-29

- Commit: Added feature integration with native code for Android (MethodChannel).
  - Introduced or expanded the functionality described by this commit.

## 2025-11-27

- Commit: Updated project documentation.
  - Improved the project documentation and clarified how the project is used or maintained.
- Commit: Fixed withOpacity() usage.
  - Improved automated build, analysis, testing, or delivery checks for the project.
- Commit: Added CI build system.
  - Improved automated build, analysis, testing, or delivery checks for the project.
- Commit: Added test functionality pokemons.
  - Added or updated automated coverage for the affected functionality.
- Commit: Added feature pokemons.
  - Introduced or expanded the functionality described by this commit.

## 2025-11-25

- Commit: Added initial project architecture.
  - Refined the project structure and responsibilities to improve maintainability and extensibility.
- Commit: Initial commit.
  - Established the initial project structure and baseline implementation.
