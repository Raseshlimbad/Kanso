# Kanso

> **Package ID:** `com.rasesh.kanso`  
> **Status:** `v1.0.0-rc1` — Phases 0–6 complete on `develop`: Multi-Parameter Habits, Quick Idea Dumps, Smart Daily Journal, Smart Analytics Dashboard, Offline JSON Backup/Restore, Archived Habits, and Android 17 polish!  
> **Target Platform:** Android 17 (API Level 37) first, built in Flutter for future iOS support.

**Kanso** is a simple, direct, offline-first **Habit Tracker, Quick Idea Dump, Smart Daily Journal, and Self-Analytics Dashboard** built with Flutter. Designed as an ever-refreshing day-to-day driver with an original **Dark Pastel** aesthetic to help you stay organized, motivated, and reflective.

---

## Core Features

- **Multi-Parameter Habit Tracking:** Track Yes/No, numeric counts, durations/measurements, and rating scales.
- **Pastel Heatmaps, Calendar & Per-Day Notes:** GitHub-style shaded pastel contribution grids, full monthly calendar backfilling, and notes attached to any habit on any day.
- **Quick Idea Dumps:** Frictionless visual cards with pastel accents, tags, pinning, and instant search.
- **Auto-Linked Daily Journal:** Every daily journal entry automatically surfaces a visual **Day Snapshot** of that day's completed/partial habits, habit notes, and captured idea cards.
- **Smart Monthly & Custom Date-Range Analytics:** Interactive dashboard for monthly reviews and custom date-range analysis—covering consistency scores, habit parameter totals/averages, mood trends, habit-mood correlations, and best day-of-week patterns.

---

## Visual Direction — Kanso Dark Pastel

An original monochrome-dark ink foundation (`#0D0E11` canvas, `#15171C` cards, `#F2EFE9` warm alabaster text) paired with soft, refreshing pastel accents (**Matcha Sage** `#A8D5BA`, **Soft Lavender** `#C7B8EA`, **Warm Peach** `#F6C6A5`, **Powder Sky** `#A5D1F3`, **Blush Rose** `#F2B5C4`, **Buttercream** `#F4E1A1`).

---

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Storage:** SQLite via `sqflite` (100% offline-first, zero codegen) + `sqflite_common_ffi` for in-memory unit tests
- **Navigation:** GoRouter (4-tab adaptive layout: `Habits`, `Ideas`, `Journal`, `Analytics`)
- **Target Android SDK:** Android 17 (`compileSdk = 37`, `targetSdk = 37`, `minSdk = 24`) ([Android 17 SDK setup](https://developer.android.com/about/versions/17/setup-sdk))
- **CI/CD & Cloud Testing:** GitHub Actions — automated format/analyze/test (`ci.yml`), cloud Android 17 emulator E2E tests (`android-emulator-test.yml`), and cloud `.apk`/`.aab` builds (`android-build.yml`)

---

## Repository Structure

```text
Kanso/
├── .github/workflows/       # CI checks, Android 17 emulator E2E tests & cloud APK/AAB builds
├── android/                 # Android 17 (API 37) build configuration
├── integration_test/        # End-to-end Android 17 emulator tests
├── lib/
│   ├── app/                 # Root KansoApp widget
│   ├── core/                # Kanso Dark Pastel theme, SQLite DB, providers, GoRouter, utils
│   └── features/
│       ├── habits/          # Multi-parameter habits, pastel heatmaps, calendar, day notes
│       ├── ideas/           # Quick idea-dump card board
│       ├── journal/         # Daily journal + auto-linked Day Snapshot
│       └── analytics/       # Smart Monthly Analysis & Custom Date-Range Dashboard
├── test/                    # Unit & widget tests
├── ROADMAP_AND_GUIDE.md     # Complete architecture, design tokens, workflow & phased roadmap
├── CHANGELOG.md             # Semantic version changelog
└── README.md                # Living project overview (updated per milestone)
```

---

## Development & Build Workflow (Zero Android Studio)

Full setup, Android 17 checklist, Git branching rules, and phased milestones live in **[ROADMAP_AND_GUIDE.md](./ROADMAP_AND_GUIDE.md)**.

- **Automated Verification & Cloud Emulator:** Every PR/push runs `dart format`, `flutter analyze`, `flutter test`, and headless **Android 17 (API 37)** emulator tests in GitHub Actions.
- **Android APK builds:** Built automatically in the cloud via GitHub Actions and published as downloadable build artifacts/releases.
- **Git standards:** `main` (releases), `develop` (integration), `feat/*` / `fix/*` / `ci/*` branches with [Conventional Commits](https://www.conventionalcommits.org/).

---

## Progress Log

| Date | Milestone | Summary |
| :--- | :--- | :--- |
| 2026-11-28 | Phase 0 (Docs) | Finalized **Kanso** (`com.rasesh.kanso`), original **Kanso Dark Pastel** theme, Smart Monthly & Custom Date-Range Analytics scope, and phased roadmap in `ROADMAP_AND_GUIDE.md` & `README.md`. |
| 2026-11-28 | Phase 0 (Setup) | Scaffolded Flutter app shell (`com.rasesh.kanso`), Kanso Dark Pastel theme, adaptive 4-tab GoRouter, Android 17 (API 37) Gradle config, GitHub Actions CI/APK workflows, and local `main`/`develop` Git branches. |
| 2026-11-28 | Phase 1 + E2E CI | Added cloud Android 17 emulator integration-test workflow (`android-emulator-test.yml`), offline SQLite database (`habits`, `habit_logs`, `idea_cards`, `journal_entries`), domain models, all 4 repositories, Riverpod providers, and `sqflite_common_ffi` unit tests. |
| 2026-11-28 | Phase 2 (Habits UI) | Built multi-parameter Habit Tracker UI (`HabitsScreen`, `HabitDetailScreen`), custom-painted pastel heatmap grid, monthly calendar backfilling, per-day habit notes sheet, streak stats, and `--no-fatal-infos` CI fix. |
| 2026-11-28 | Phase 2 UX + Phase 3 | Added interactive Year/Month/Date pickers, one-tap register/unregister toggle, parameter presets, keyboard value input, accelerating steppers, and built the full **Quick Idea Dumps** card board (`IdeasScreen`, `IdeaFormSheet`, search, tags, pinning, undo delete). |
| 2026-11-28 | Phase 4 (Journal) | Built **Smart Daily Journal** (`JournalScreen`, `JournalController`, `DaySnapshotCard`) with automatic daily habit/note/idea snapshots, 1–5 pastel mood check-in, guided reflection prompts, History sheet, and debounced auto-save. |
| 2026-11-28 | Phase 5 (Analytics) | Built **Smart Monthly & Custom Date-Range Analytics Dashboard** (`AnalyticsScreen`, `AnalyticsController`, custom-painted `ConsistencyRing`, `DailyTrendChart`, `WeekdayRhythmChart`, Mood-vs-Habit insights, and Habit Breakdown cards). |
| 2026-11-29 | Phase 6 (Backup & Polish) | Added offline JSON `BackupService` (local snapshots, clipboard export, validated Merge/Replace import), `SettingsScreen` (data overview, saved backups, archived habits manager, reset), Archive action in `HabitDetailScreen`, and round-trip backup tests. |
