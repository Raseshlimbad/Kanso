@AGENTS.md

# Kanso · Claude Code notes

AGENTS.md (imported above) is the main rulebook and wins on any conflict.
This file only adds how Claude should work with Rasesh and which skills to use.
Design details live in DESIGN.md; history in CHANGELOG.md; open fixes in Audit.md.

## About Kanso
Offline-first personal Android app (Flutter): habits, quick ideas, daily journal,
analytics. Package `com.rasesh.kanso`. Personal use now; Play Store maybe later.

## Working with Rasesh
- Rasesh is new to app development. Explain in plain language: what you will
  change, why, and what it means for the app. Define jargon the first time.
- Ask before big decisions: new packages, database schema changes, architecture
  or navigation changes, theme/token changes, deleting or moving files, releases.
- Prefer small, reviewable steps. Show the plan first for anything over ~3 files.
- If something is a guess, say so. Never claim tests passed without running them.

## Skills to use
| Task | Skill |
| :--- | :--- |
| Overflow / "RenderFlex overflowed" / unbounded height | `flutter-fix-layout-issues` |
| Phone + tablet + landscape layouts | `flutter-build-responsive-layout` |
| Widget tests / unit tests / integration tests | `flutter-add-widget-test`, `dart-add-unit-test`, `flutter-add-integration-test` |
| Analyzer warnings, lint fixes | `dart-run-static-analysis` |
| `pub get` version conflicts | `dart-resolve-package-conflicts` |
| Layering questions (UI / logic / data) | `flutter-apply-architecture-best-practices` (Kanso's layout in AGENTS.md wins) |
| Backup JSON models | `flutter-implement-json-serialization` |
| Component structure, accessibility, spacing | `material-3` |
| UX review, pre-delivery checklist | `ui-ux-pro-max` (stack: `flutter`) |

Do not use for Kanso: `flutter-use-http-package` (app is offline, no INTERNET
permission), and the Pro Max `banner-design`, `brand`, `slides`, `ui-styling`
(web/marketing) or any skill that calls external image APIs.

## Flutter / Dart conventions (summary; full rules in AGENTS.md)
- Dart `^3.7`, Riverpod, GoRouter, sqflite. Feature-first folders under `lib/features/`.
- Logic in controllers or domain helpers; all SQLite access via `*Repository`.
- Use `const` and `final` where possible; wrap fire-and-forget futures in `unawaited`.
- Format, analyze, and test before every commit (same as CI):
  `dart format lib test integration_test` · `flutter analyze` · `flutter test`

## Design rules
- Three theme styles: **Kanso Ink** (default: Paper / Ink night), **Kanso Pastel**
  and **Pure Monochrome**, each in Light, Dark and Auto. Every screen must work in
  all of them. Rasesh kept Pastel on purpose (2026-12-15).
- English only: no Japanese words or characters in the UI (Rasesh, 2026-12-15).
- Sounds: when the phone is on silent/vibrate, vibrate instead of playing sound.
- Colors come from `context.kanso` (`KansoPalette`). Never hardcode hex in widgets.
- Use Material 3 for component behavior, touch targets (≥48dp), contrast and
  8dp spacing. Do **not** switch to M3 dynamic color, `ColorScheme.fromSeed`, or
  Roboto: Kanso's own palette and its 5 bundled fonts stay.
- UI UX Pro Max palettes, styles and font pairings are ideas only. Propose them
  to Rasesh; never apply them without a yes.

## Safe working
- Ask before installing anything (SDKs, packages, plugins, tools).
- Never add network access, analytics, ads or tracking SDKs.
- No secrets in code or Git: keystores, passwords, API keys stay out of the repo.
- Keep commits small, one change each, Conventional Commit messages.
- Ask before `git push`, `gh` commands, merges to `main`, or tags (see AGENTS.md §5).
- Never mention external inspiration app names anywhere (AGENTS.md §3).

## Environment notes (verify; may be out of date)
- Flutter 3.50.1 (Dart 3.14.0) is installed at `/Users/rasesh/flutter`
  (moved there 2026-12-15). It is not on `PATH` yet, so call
  `~/flutter/bin/flutter` and `~/flutter/bin/dart` by full path.
- The Mac's disk is nearly full (under 1 GB free on 2026-12-15). Avoid large
  downloads and builds locally; CI on GitHub Actions does formatting, tests and APK builds.
- Android SDK and CocoaPods are not installed locally (not needed for now).

## Project status (update as you go)
- Version: 1.8.0+19 (pubspec). v1.8.0 = phase 7 share target, launcher shortcuts and
  home widget, all native (see AGENTS.md §2). v1.7.0 = phase 6 journal weather (moods 1-5 shown as
  Stormy/Rainy/Cloudy/Sunny/Rainbow), day ticket, stamp book `/journal/stamps`, Kanso score
  and sentence insights (`analytics/domain/analytics_insights.dart`); no schema change. v1.6.0 = phase 5 idea tickets (schema v6: stage,
  headspace, prompt_*, links_json, outcome; Dump it here sheet, ticket platform,
  Thinking time screen at `/ideas/think?idea=`). v1.4.0 = Kanso Ink look, Sound & feel, new Today
  (phases 1-3, schema v4). v1.5.0 = phase 4 reminders (schema v5 `habits.reminder_minute`,
  native alarms in `KansoReminders.kt`, Settings → Reminders, weekly Thinking time).
- Build plan phases 1-7 are all implemented.
- `AnalyticsInsightBanner` is no longer used (kept until Rasesh OKs deleting it).
- Old `IdeaCardTile` / `IdeaCardsSliver` (grid cards) are no longer used (kept until
  Rasesh OKs deleting them); `IdeaSectionHeaderSliver` in that file is still used.
- Kotlin can be type-checked in the cloud container with kotlinc + Robolectric
  `android-all` + the Flutter embedding jar (no Android SDK needed).
- Old `HabitOverviewCard` / `HabitQuickActionButton` are no longer used on Today
  (kept until Rasesh OKs deleting them).
- Done: Phase 8 step 1 (test helpers in `test/helpers/`, tests mirror `lib/`, 13 tests).
- Done: Phase 8 step 2 (`lib/core/theme/kanso_tokens.dart`; not used by screens yet).
- Done: Phase 8 step 3 (shared UI kit in `lib/core/ui/`, import `kanso_ui.dart`; not used by screens yet).
- Done: Phase 8 step 4 (`KansoRoutes`, `core/router/shell/`).
- Steps 1–4 squash-merged into local `develop` (a1b8c12, not pushed).
- Phase 8 step 5 done for all 5 features (controllers/ screens/ widgets/).
- develop pushed to GitHub on 2026-12-15 up to the Analytics split (7469aa1).
- Done: Phase 8 step 6 (schema + one file per upgrade step in `core/database/migrations/`;
  to change the DB, follow the 4 steps at the top of `kanso_migrations.dart`).
- Done: Phase 8 step 7 (domain tests; streak maths now in `habits/domain/habit_streaks.dart`).
  Use `DateKey.addDays`, never `Duration(days: n)`, for calendar-day maths (DST bug fixed 2026-12-15).
- Done: Phase 8 step 8. Widgets import `package:material_ui/material_ui.dart`
  (not `flutter/material.dart`); CI runs `flutter analyze --fatal-infos`, so any info fails CI.
- Phase 8 complete. Phase 9 steps 1–8 done (Today tab, habit detail tabs, Journal, Ideas,
  Analytics, Settings sub-pages, a11y). Step 9 = TalkBack check on a real phone with the APK.
- Git flow Rasesh wants: branch from develop → implement → squash-merge into develop (one clean commit per chunk).
- Decided 2026-12-15: darken muted text everywhere (§6.6); Habits tab renamed Today (§8.1).
- Widget tests for large text: set `tester.platformDispatcher.textScaleFactorTestValue = 2`
  on a 390-wide window; the framework fails the test on any overflow.
- Known issues: see Audit.md (Audit #2 is the current one).
