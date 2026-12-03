# Kanso Codebase Audit (`Audit.md`)

- **Audit Date:** 2026-12-02
- **Audited Version:** `v1.1.0+11` (`main` @ `eb1e07c`, `develop` @ `97e4ff7`)
- **Scope:** Architecture, Static Analysis, and Responsive Layout / Overflow Resilience

---

## Executive Scorecard

| Area | Status | Summary |
| :--- | :---: | :--- |
| **Architecture** | Strong | Clean feature-first `domain`/`data`/`presentation` separation with Riverpod DI; 3 boundary & file-size cleanups recommended |
| **Static Analysis** | Strong | All 3 strict Dart type checks enabled with zero `// ignore:` suppressions; 3 additional lints & explicit formatter block recommended |
| **Responsive Layout** | Good (Wide/Small Gaps) | No orientation locks and solid `LayoutBuilder` navigation shell (`720px` breakpoint); 3 screens need `maxWidth` constraints, 6 `MediaQuery.of` calls need narrowing, and 2 modal sheets need scroll guards |

---

## 1. Architecture Audit

### What Is Working Well
- Clean feature-first layered layout across `habits`, `ideas`, `journal`, `analytics`, and `settings`.
- Central dependency injection in `lib/core/providers/kanso_providers.dart` cleanly wires `KansoDatabase`, `BackupService`, and feature repositories.
- Core domain Views do not execute raw SQLite queries directly.

### Findings & Suggested Fixes

#### A1. Direct SQLite Access in `AppearanceController`
- **Location:** `lib/core/theme/kanso_appearance.dart` (lines 237, 288)
- **Finding:** `AppearanceController` accesses `ref.read(kansoDatabaseProvider).raw` directly to read/write `app_preferences` instead of delegating to a repository.
- **Suggested Fix:** Extract a lightweight `PreferencesRepository` under `lib/core/database/` (or `lib/features/settings/data/`), register it in `lib/core/providers/kanso_providers.dart`, and inject it into `AppearanceController`. This makes theme/font/icon persistence easier to fake in unit tests and enforces a uniform Data layer boundary.

#### A2. Business Logic & Large File Sizes in Presentation Screens
- **Locations:**
  - `lib/features/habits/presentation/habits_screen.dart` (~57 KB)
  - `lib/features/settings/presentation/settings_screen.dart` (~48 KB)
- **Finding:** `_HabitsScreenState` owns filter/sort state (`_statusFilter`, `_typeFilter`, `_categoryFilter`, `_sortOrder`), executes `_applyFilterAndSort(...)`, and computes `_topActiveStreak(...)` directly inside the widget state. `settings_screen.dart` bundles all appearance cards, backup dialogs, and icon picker tiles into a single file.
- **Suggested Fix:**
  - Move habit filter/sort state and derived visible-habit list into `HabitsController` (or a derived Riverpod provider) so filter/sort behavior can be unit-tested without pumping widgets.
  - Extract sub-widgets (`_WeekStripSelector`, `_CategoryRingsRow`, `_TodaysReadCard`, `_HabitOverviewCard` in Habits; backup dialogs & appearance cards in Settings) into each feature's `presentation/widgets/` directory.

#### A3. Router Executing Domain Mutations
- **Location:** `lib/core/router/app_router.dart` (lines 166–198)
- **Finding:** `_KansoShellScaffold` imports `habits_controller.dart` and `ideas_controller.dart` to execute `createHabit` and `createIdea` directly inside the router file.
- **Suggested Fix:** Extract the universal quick-capture bottom sheet into a shared presentation widget (e.g. `lib/core/widgets/quick_capture_sheet.dart`) so `app_router.dart` remains strictly responsible for route definitions and shell layout.

---

## 2. Static Analysis Audit

### What Is Working Well
- `analysis_options.yaml` includes `package:flutter_lints/flutter.yaml` and enables `strict-casts: true`, `strict-inference: true`, and `strict-raw-types: true`.
- Key safety and style rules are active: `prefer_const_constructors`, `prefer_const_declarations`, `prefer_final_locals`, `avoid_print`, and `unawaited_futures`.
- **Zero** `// ignore:` or `// ignore_for_file:` suppressions exist across `lib/` and `test/`.
- GitHub Actions CI (`flutter analyze --no-fatal-infos`) is green on `develop`.

### Findings & Suggested Fixes

#### S1. Missing High-Value Safety Lints & Formatter Block
- **Location:** `analysis_options.yaml`
- **Finding:** Several high-signal Dart safety lints and explicit formatter/exclude blocks are not yet declared.
- **Suggested Fix:** Update `analysis_options.yaml` to add:
  ```yaml
  analyzer:
    exclude:
      - "**/*.g.dart"
    language:
      strict-casts: true
      strict-inference: true
      strict-raw-types: true

  linter:
    rules:
      prefer_const_constructors: true
      prefer_const_declarations: true
      prefer_final_locals: true
      avoid_print: true
      unawaited_futures: true
      await_only_futures: true
      use_super_parameters: true
      avoid_catching_errors: true

  formatter:
    page_width: 80
  ```

#### S2. CI Analyzer Strictness
- **Location:** `.github/workflows/ci.yml`
- **Finding:** CI currently runs `flutter analyze --no-fatal-infos`.
- **Suggested Fix:** Once Flutter 3.47+ deprecation info notices are addressed, tighten CI to `--fatal-infos` (or configure explicit `analyzer: errors:` severities) so lint regressions fail PRs automatically.

---

## 3. Responsive Layout & Overflow Audit

### What Is Working Well
- **No Orientation Locks:** Zero `screenOrientation` attributes in `android/app/src/main/AndroidManifest.xml` and zero `setPreferredOrientations` calls in `lib/` (foldable & multi-window ready).
- **Window-Width-Driven Shell:** `lib/core/router/app_router.dart` switches cleanly between `NavigationRail` (`constraints.maxWidth >= 720`) and `_FloatingPillNavBar` (capped at `maxWidth: 440`).
- **Zero Orientation Anti-Patterns:** No `OrientationBuilder` or `MediaQuery.orientationOf` layout switches anywhere in `lib/`.
- **Adaptive Grids & Constrained Settings:** `habits_screen.dart` (`>= 680`) and `ideas_screen.dart` (`>= 720`) use `SliverLayoutBuilder`, and `settings_screen.dart` caps width at `ConstrainedBox(maxWidth: 680)`.

### Findings & Suggested Fixes

#### R1. Unconstrained Wide-Screen Stretching on 3 Primary Screens
- **Locations:**
  - `lib/features/journal/presentation/journal_screen.dart`
  - `lib/features/analytics/presentation/analytics_screen.dart`
  - `lib/features/habits/presentation/habit_detail_screen.dart`
- **Finding:** All three screens render full-width `ListView`s without a `Center` + `ConstrainedBox`, causing editors, mood rows, charts, and calendars to stretch edge-to-edge on tablets and landscape windows.
- **Suggested Fix:** Wrap the body `ListView` on each screen in `Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: ...))` (matching the pattern already used in `settings_screen.dart`). Optionally cap the top header/pulse section in `habits_screen.dart` similarly.

#### R2. Broad `MediaQuery.of(context)` Subscriptions (6 Locations)
- **Locations:**
  - `lib/features/journal/presentation/journal_screen.dart:612`
  - `lib/features/habits/presentation/habits_screen.dart:460`
  - `lib/features/settings/presentation/settings_screen.dart:565`
  - `lib/features/habits/presentation/widgets/habit_note_sheet.dart:60`
  - `lib/features/habits/presentation/widgets/habit_form_sheet.dart:176`
  - `lib/features/ideas/presentation/widgets/idea_form_sheet.dart:144`
- **Finding:** Using `MediaQuery.of(context).size` or `.viewInsets` subscribes widgets to *all* `MediaQueryData` changes, causing unnecessary rebuilds.
- **Suggested Fix:** Replace with `MediaQuery.sizeOf(context)` and `MediaQuery.viewInsetsOf(context)` across all 6 locations.

#### R3. Rigid Grid Extents & Fixed Column Counts
- **Locations:**
  - `lib/features/habits/presentation/habits_screen.dart:393–400` (`crossAxisCount: 2`, `mainAxisExtent: 92 / 205`)
  - `lib/features/ideas/presentation/ideas_screen.dart:479–484` (`mainAxisExtent: 176`)
  - `lib/features/settings/presentation/settings_screen.dart:198–202` (`crossAxisCount: 4`, `childAspectRatio: 0.84`)
- **Finding:** Fixed `mainAxisExtent` pixel heights can clip content or trigger `RenderFlex overflowed` when users enable larger system font scales, and a fixed 4-column grid in Settings gets cramped in narrow split-screen windows.
- **Suggested Fix:** Switch the icon grid and adaptive card grids to `SliverGridDelegateWithMaxCrossAxisExtent` and verify card heights with `textScaler: TextScaler.linear(1.3)` in widget tests.

#### R4. Unbounded Modal Bottom Sheets on Short Landscape Viewports
- **Locations:**
  - `lib/core/router/app_router.dart` (`_openUniversalQuickSheet`)
  - `lib/features/ideas/presentation/ideas_screen.dart` (`_openQuickActionsSheet`)
- **Finding:** Neither sheet sets `isScrollControlled: true` or wraps its column in a bounded `SingleChildScrollView`, which can overflow vertically on short landscape or split-screen viewports.
- **Suggested Fix:** Set `isScrollControlled: true`, constrain `maxHeight: MediaQuery.sizeOf(context).height * 0.85`, and wrap the sheet content in `SingleChildScrollView` (matching the pattern already verified in `habits_screen.dart` and `journal_screen.dart`).

---

## Prioritized Implementation Checklist

### P1 — High Impact / Quick Wins (Responsive & Overflow)
- [x] **R1:** Add `Center` + `ConstrainedBox(maxWidth: 760)` to `JournalScreen`, `AnalyticsScreen`, and `HabitDetailScreen`.
- [x] **R2:** Replace all 6 `MediaQuery.of(context)` calls with `MediaQuery.sizeOf(context)` / `MediaQuery.viewInsetsOf(context)`.
- [x] **R4:** Make `_openUniversalQuickSheet` (`quick_capture_sheet.dart`) and `_openQuickActionsSheet` (`ideas_screen.dart`) `isScrollControlled: true` with bounded scrollable bodies.

### P2 — Structural & Scalability Cleanups
- [x] **R3:** Migrate rigid grids in `settings_screen.dart`, `habits_screen.dart`, and `ideas_screen.dart` to `SliverGridDelegateWithMaxCrossAxisExtent` with generous extents.
- [x] **A1:** Extract `PreferencesRepository` (`lib/core/database/preferences_repository.dart`) so `AppearanceController` no longer queries `KansoDatabase.raw` directly.
- [x] **A2:** Move habit filter/sort state and pure streak/filter helpers out of `_HabitsScreenState` into `habits_controller.dart` (`habitFilterProvider`, `filterAndSortHabits`, `computeTopActiveStreak`).
- [x] **A3:** Move universal quick-capture sheet out of `app_router.dart` into `lib/core/widgets/quick_capture_sheet.dart`.

### P3 — Tooling & Static Analysis Hardening
- [x] **S1:** Add `await_only_futures`, `use_super_parameters`, `avoid_catching_errors`, `formatter:`, and `analyzer: exclude:` to `analysis_options.yaml`.
- [ ] **S2:** Re-evaluate enabling `--fatal-infos` in `.github/workflows/ci.yml` after Flutter deprecation cleanup.
