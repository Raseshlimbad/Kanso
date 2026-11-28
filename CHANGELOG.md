# Changelog

All notable changes to **Kanso** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Cloud Android 17 Emulator Testing:** Added `.github/workflows/android-emulator-test.yml` (using `reactivecircus/android-emulator-runner@v2` on KVM-accelerated `ubuntu-latest` with `api-level: 37`) and `integration_test/app_test.dart`.
- **Phase 1 Core Data Layer (`sqflite` offline SQLite):**
  - Relational schema v1 (`habits`, `habit_logs`, `idea_cards`, `journal_entries`) with foreign keys, unique constraints, and date indexes (`KansoDatabase`).
  - Domain models (`Habit`, `HabitLog`, `IdeaCard`, `JournalEntry`, `DailyJournalSnapshot`, `DateRangeAnalytics`, `HabitRangeStats`) and `DateKey` utilities.
  - Repositories (`HabitRepository`, `IdeaRepository`, `JournalRepository`, `AnalyticsRepository`) wired via Riverpod (`kanso_providers.dart`).
  - In-memory SQLite unit tests (`test/core/kanso_repositories_test.dart`) using `sqflite_common_ffi`.

## [0.1.0] - 2026-11-28

### Added
- Phase 0 project scaffolding for **Kanso** (`com.rasesh.kanso`).
- Original **Kanso Dark Pastel** Material 3 theme and color tokens.
- Adaptive 4-tab navigation shell (`Habits`, `Ideas`, `Journal`, `Analytics`) using `go_router`.
- Android 17 (API level 37) Gradle configuration (`compileSdk = 37`, `targetSdk = 37`, `minSdk = 24`) with predictive back enabled.
- GitHub Actions CI workflow (`.github/workflows/ci.yml`) and cloud APK/AAB workflow (`.github/workflows/android-build.yml`).

## [0.0.1] - 2026-11-28

### Added
- Complete phased roadmap and zero-Android-Studio developer guide (`ROADMAP_AND_GUIDE.md`).
- Living project overview (`README.md`).
