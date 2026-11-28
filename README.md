# Kanso

> **Package ID:** `com.rasesh.kanso`  
> **Status:** `v0.1.0-phase0` — Phase 0 foundation scaffolded (Kanso Dark Pastel theme, 4-tab adaptive shell, Android 17 config, GitHub Actions CI/CD, and local Git branches).  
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
- **State Management:** Riverpod
- **Local Storage:** Drift (SQLite — 100% offline-first)
- **Navigation:** GoRouter (4-tab adaptive layout: `Habits`, `Ideas`, `Journal`, `Analytics`)
- **Charts & Heatmaps:** CustomPainter + `fl_chart`
- **Target Android SDK:** Android 17 (`compileSdk = 37`, `targetSdk = 37`) ([Android 17 SDK setup](https://developer.android.com/about/versions/17/setup-sdk))
- **CI/CD:** GitHub Actions (automated lint, tests, and cloud `.apk`/`.aab` builds without Android Studio)

---

## Repository Structure

```text
Kanso/
├── .github/workflows/       # CI checks & cloud Android APK/AAB builds
├── android/                 # Android 17 (API 37) build configuration
├── ios/                     # Reserved for future iOS builds
├── lib/
│   ├── app/                 # Root KansoApp widget
│   ├── core/                # Kanso Dark Pastel theme, Drift DB, GoRouter, shared widgets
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

- **Local preview & testing:** Run via lightweight Flutter SDK (`flutter analyze`, `flutter test`, `flutter run -d chrome`).
- **Android APK builds:** Built automatically in the cloud via GitHub Actions and published as downloadable build artifacts/releases.
- **Git standards:** `main` (releases), `develop` (integration), `feat/*` / `fix/*` / `ci/*` branches with [Conventional Commits](https://www.conventionalcommits.org/).

---

## Progress Log

| Date | Milestone | Summary |
| :--- | :--- | :--- |
| 2026-11-28 | Phase 0 (Docs) | Finalized **Kanso** (`com.rasesh.kanso`), original **Kanso Dark Pastel** theme, Smart Monthly & Custom Date-Range Analytics scope, and phased roadmap in `ROADMAP_AND_GUIDE.md` & `README.md`. |
| 2026-11-28 | Phase 0 (Setup) | Scaffolded Flutter app shell (`com.rasesh.kanso`), Kanso Dark Pastel theme, adaptive 4-tab GoRouter, Android 17 (API 37) Gradle config, GitHub Actions CI/APK workflows, and local `main`/`develop` Git branches. |
