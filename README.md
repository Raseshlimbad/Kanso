# Kanso

> **Package ID:** `com.rasesh.kanso`  
> **Status:** `v1.3.0` released (UX redesign: Today tab, tabbed habit detail, editor-first Journal, Settings sub-pages, accessibility). See [CHANGELOG.md](./CHANGELOG.md).  
> **Target Platform:** Android 17 (API Level 37) first, built in Flutter for future iOS support.

**Kanso** is a simple, direct, offline-first **Habit Tracker, Quick Idea Dump, Smart Daily Journal, and Self-Analytics Dashboard** built with Flutter. Designed as an ever-refreshing day-to-day driver with three original theme styles, **Kanso Ink**, **Kanso Pastel** and **Pure Monochrome**, to help you stay organized, motivated, and reflective.

---

## Core Features

- **Multi-Parameter Habit Tracking:** Track Yes/No, numeric counts, durations/measurements, and rating scales.
- **Pastel Heatmaps, Calendar & Per-Day Notes:** GitHub-style shaded pastel contribution grids, full monthly calendar backfilling, and notes attached to any habit on any day.
- **Quick Idea Dumps:** Frictionless visual cards with pastel accents, tags, pinning, and instant search.
- **Auto-Linked Daily Journal:** Every daily journal entry automatically surfaces a visual **Day Snapshot** of that day's completed/partial habits, habit notes, and captured idea cards.
- **Smart Monthly & Custom Date-Range Analytics:** Interactive dashboard for monthly reviews and custom date-range analysis—covering consistency scores, habit parameter totals/averages, mood trends, habit-mood correlations, and best day-of-week patterns.

---

## Visual Direction

- **Three theme styles:** **Kanso Ink** (warm paper, black ink, a red seal and natural dyes; Paper light and Ink night dark), **Kanso Pastel** (airy light, calm ink dark, 18 pastel accents) and **Pure Monochrome** (pure black and white), each in Light, Dark and Auto.
- **Today:** habits grouped into morning, day and night; tap to stamp a red seal, swipe for a rest day that keeps your streak, a seed of the day from your ideas, and a small nature note for the week.
- **Idea tickets:** dump an idea in seconds, then grow it in Thinking time from seed to sprout to bloom, or turn it into a ritual or a journal entry.
- **Journal and insights:** note the weather inside you, see the day as a ticket, flip through a monthly stamp book, and read your month as a Kanso score and a few plain sentences.
- **Quick capture:** share text from any app into Kanso, long-press the app icon for shortcuts, and add the "Kanso today" home-screen widget.
- **Reminders:** a gentle daily nudge per habit (skipped once it is stamped) and a weekly Thinking time reminder, all offline.
- **Sound & feel:** four soft offline sounds with matching vibration; on a silent phone Kanso vibrates instead.
- **Five bundled fonts** (work offline) and **eight switchable launcher icons**.
- Full tokens, components and the v1.3 redesign spec: **[DESIGN.md](./DESIGN.md)**.

---

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (`flutter_riverpod`)
- **Local Storage:** SQLite via `sqflite` (100% offline-first, zero codegen) + `sqflite_common_ffi` for in-memory unit tests
- **Navigation:** GoRouter (4-tab adaptive layout: `Habits`, `Ideas`, `Journal`, `Analytics`, plus `Settings`)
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
│   ├── core/                # Theme & tokens, shared UI kit, SQLite DB, backup, providers, router, utils
│   └── features/            # Each has domain/ · data/ · presentation/
│       ├── habits/          # Multi-parameter habits, pastel heatmaps, calendar, day notes
│       ├── ideas/           # Quick idea-dump card board
│       ├── journal/         # Daily journal + auto-linked Day Snapshot
│       ├── analytics/       # Smart Monthly Analysis & Custom Date-Range Dashboard
│       └── settings/        # Appearance, backup/restore, archived habits
├── test/                    # Unit & widget tests (mirrors lib/)
├── AGENTS.md                # Engineering rules and target folder layout (for people and AI agents)
├── DESIGN.md                # Design system + v1.3 redesign spec
├── ROADMAP_AND_GUIDE.md     # Architecture, workflow & phased roadmap
├── Audit.md                 # Code audits and fix tracker
├── CHANGELOG.md             # Semantic version changelog
└── README.md                # Living project overview (updated per milestone)
```

---

## Development & Build Workflow (Zero Android Studio)

Full setup, Android 17 checklist, Git branching rules, and phased milestones live in **[ROADMAP_AND_GUIDE.md](./ROADMAP_AND_GUIDE.md)**.

- **Automated Verification & Cloud Emulator:** Every PR/push runs `dart format`, `flutter analyze`, `flutter test`, and headless **Android 17 (API 37)** emulator tests in GitHub Actions.
- **Android APK builds:** Built automatically in the cloud via GitHub Actions and published as downloadable build artifacts/releases.
- **Git standards:** `main` (releases), `develop` (integration), `feature/*` / `fix/*` / `ci/*` / `docs/*` branches with [Conventional Commits](https://www.conventionalcommits.org/).
- **Local checks (optional):** Flutter lives at `~/flutter`. Run `~/flutter/bin/flutter analyze` and `~/flutter/bin/flutter test` before pushing.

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
| 2026-11-29 | v1.0.0 – v1.1.0 | Two theme styles (Kanso Pastel, Pure Monochrome), 5 bundled fonts, 8 launcher icons, 18 pastels. |
| 2026-12-03 | v1.1.1 | Architecture, static analysis and responsive layout fixes from the first audit. |
| 2026-12-15 | v1.3.0 | Phase 9 UX redesign: Today tab, habit detail tabs, editor-first Journal, pinned Ideas search, chart summaries, Settings sub-pages, darker muted text, 12sp minimum, 104 tests. |
| 2026-12-15 | v1.2.0 | Phase 8 restructure: feature folders, shared UI kit, migrations in files, 83 tests, Merge-restore and daylight-saving date fixes, `material_ui`, strict CI. |
| 2026-12-15 | Planning | Audit #2 and plan for the v1.2 restructure and v1.3 UX redesign (`Audit.md`, `DESIGN.md` Part II, roadmap Phases 8–9). |
