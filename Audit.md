# Kanso Codebase Audit (`Audit.md`)

---

# Audit #2 — Structure & UX (2026-12-15)

- **Audited Version:** `v1.1.1+12` (`develop` @ `98e5127`)
- **Scope:** Code structure for long-term maintenance, design consistency, accessibility
- **Plan that fixes these:** `ROADMAP_AND_GUIDE.md` Phases 8–9, `DESIGN.md` Part II

## Scorecard

| Area | Status | Summary |
| :--- | :---: | :--- |
| **File size & structure** | Needs work | 6 presentation files are 739–1,452 lines; screens hold many private widgets |
| **Tests** | Weak | 1 widget test, 3 logic tests, 4 repository tests, 1 integration test |
| **Design consistency** | Needs work | No spacing/radius/type tokens; ~20 font sizes, ~15 radii, off-grid spacing |
| **Accessibility** | Needs work | Muted text below 4.5:1 in all 4 palettes; 31 texts under 12sp; few semantic labels |

## Findings

#### B1. Very large presentation files
- `habits_screen.dart` 1,452 · `settings_screen.dart` 1,324 · `habit_value_controls.dart` 1,038 · `journal_screen.dart` 912 · `analytics_screen.dart` 817 · `ideas_screen.dart` 739 lines.
- **Fix:** Phase 8 step 5. Split per `AGENTS.md` §4 size rules.

#### B2. Thin test coverage
- `test/widget_test.dart` holds 1 widget test plus 3 logic tests; no tests for Journal, Ideas, Analytics or Settings screens, migrations, or streak/date-range edge cases.
- **Fix:** Phase 8 steps 1, 6, 7. Tests mirror `lib/`.

#### B3. No shared component kit
- Each screen builds its own circle buttons, section labels, pills, empty states and sheets (e.g. `_TopCircleButton`, `_SectionLabel`, `_CountPill`, `_EmptyHabitsState`, `_EmptyIdeasState`), and three separate ring/gauge painters.
- **Fix:** Phase 8 step 3 (`lib/core/ui/`, `DESIGN.md` §7).

#### B4. No design tokens for spacing, radius, type, motion
- Spacing uses 2, 3, 4, 5, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24; font sizes include 9.5, 10, 11, 11.5, 12.5, 13.5; radii range 2–24.
- **Fix:** Phase 8 step 2 (`kanso_tokens.dart`, `DESIGN.md` §6).

#### B5. Route paths typed as strings; shell UI inside the router file
- `app_router.dart` (357 lines) holds the route table plus the shell scaffold and pill nav bar.
- **Fix:** Phase 8 step 4.

#### B6. Muted text fails contrast — *fixed in v1.3.0*
- Muted ink measures 2.6–3.8 : 1 on cards (needs 4.5 : 1) and is used for readable text in ~36 places in `lib/features/`.
- **Fix:** Phase 9 step 1, option A or B in `DESIGN.md` §6.6.

#### B7. Small text and missing screen-reader labels
- 31 text styles under 12sp. 24 `IconButton`s and several custom painters (heatmap, rings, dial, charts) have no semantic description.
- **Fix:** Phase 9 step 2.

#### B8. Migrations inside the database class
- v1→v2→v3 upgrade steps live in `kanso_database.dart` with no upgrade test.
- **Fix:** Phase 8 step 6.

#### B9. Git history hygiene (info only)
- One older release commit message on `main` names external inspiration apps, which `AGENTS.md` §3 forbids. Rewriting published history is risky, so leave it; just keep new messages clean.

## Checklist
- [x] B1 · [x] B2 · [x] B3 · [x] B4 · [x] B5 · [x] B6 · [x] B7 · [x] B8 (all fixed by v1.3.0; B6 decided 2026-12-15: darker muted ink)

---

# Audit #1 — Architecture, Static Analysis & Responsive Layout (2026-12-02)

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
- [x] **S2:** Enabled `--fatal-infos` in CI (2026-12-15) after moving to the `material_ui` package and clearing all infos.
