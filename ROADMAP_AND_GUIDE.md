# Kanso — Complete Roadmap & Developer Guide

> **App Name:** Kanso (`com.rasesh.kanso`)  
> **Living Document:** This guide captures Kanso's product vision, original Dark Pastel design system, technical architecture, zero-Android-Studio build workflow, Android 17 (API 37) compliance checklist, Git/GitHub engineering standards, and phased implementation roadmap.

---

## 1. Product Vision & Design Philosophy

**Kanso** (inspired by the Japanese principle of simplicity and elimination of clutter) is a simple, direct, easy-to-use, ever-refreshing **day-to-day personal driver** built in **Flutter** for Android 17 first (and ready for iOS later). It helps you stay organized, motivated to work on yourself, and able to analyze your own patterns over time.

Taking conceptual inspiration—without copying—from [HabitKit](https://habitkit.app/), [stoic.](https://apps.apple.com/in/app/journal-habit-tracker-stoic/id1312926037), and [Habit Tracker (InnerGrow)](https://apps.apple.com/in/app/habit-tracker/id1438388363), Kanso unifies four core pillars:

1. **Multi-Parameter Habit Tracking**
   - Track habits across flexible parameter types: **Yes/No**, **Count** (e.g., 8 glasses), **Duration/Measure** (e.g., 30 min reading, 5 km run), and **Scale/Rating** (e.g., 1–5 focus/energy).
   - GitHub-style shaded tile **heatmaps** where pastel opacity reflects partial vs. full completion ([How The Habit Grid Works](https://habitkit.app/help/getting-started/how-the-grid-works)).
   - Interactive **monthly calendar** with quick backfilling for past dates.
   - **Per-day notes** attached to any individual habit on any date.
2. **Quick Idea Dumps (Card Board)**
   - Low-friction visual card layout (grid/masonry) with title, body, tags, pastel accent color, and pin toggle.
   - Instant search and tag filtering so fleeting thoughts are captured in under 2 seconds.
3. **Smart Daily Journaling (Auto-Context)**
   - Opening any day's journal entry automatically surfaces a visual **"Day Snapshot"** showing that day's completed/partial habits, habit notes, and idea-dump cards created on that date.
   - Reflection stays anchored to what actually happened without manual copy-pasting.
4. **Smart Monthly & Custom Date-Range Analytics Dashboard**
   - **Monthly Analysis:** Automatically compiles each month's completion rate, consistency score, best/weakest habits, active streaks, mood trends, habit-vs-mood correlations, and idea-capture activity.
   - **Custom Date-Range Analysis:** Select any start and end date (or quick presets like 7D, 30D, 90D, This Quarter) to dynamically inspect filtered completion rates, parameter totals/averages (e.g., total hours read, average daily rating), heatmap slices, mood trendlines, and notes/ideas from that exact period.

---

## 2. Original Design System — "Kanso Dark Pastel"

An original, calm monochrome-dark foundation paired with **soft pastel accents** so the app feels serene, legible, and refreshing every day—never harsh or cluttered.

### Surface & Ink Tokens
| Token | Hex | Role |
| :--- | :--- | :--- |
| `bgCanvas` | `#0D0E11` | Deep sumi-ink primary background |
| `bgCard` | `#15171C` | Elevated card & sheet surfaces |
| `bgSubtle` | `#1D2027` | Inputs, empty heatmap tiles, inactive chips |
| `borderHairline` | `#282C35` | Crisp 1px structural dividers |
| `textPrimary` | `#F2EFE9` | Warm alabaster primary text (easy on eyes) |
| `textSecondary` | `#9A9FA8` | Muted stone labels & timestamps |
| `textMuted` | `#5E6470` | Placeholders & subdued future dates |

### Pastel Accent Palette (Habits, Idea Cards, Mood & Charts)
| Pastel Name | Hex | Primary Usage |
| :--- | :--- | :--- |
| **Matcha Sage** | `#A8D5BA` | Primary brand accent, completed habits, positive trendlines |
| **Soft Lavender** | `#C7B8EA` | Daily journal accents, reflection cards |
| **Warm Peach** | `#F6C6A5` | Quick idea dumps, highlights, pinned cards |
| **Powder Sky** | `#A5D1F3` | Duration/measurement habits, analytics charts |
| **Blush Rose** | `#F2B5C4` | Gentle alerts, low-mood markers, quit-habit warnings |
| **Buttercream** | `#F4E1A1` | Streaks, milestones, personal bests |

### Heatmap Shading Rules
- **Empty day:** `#1D2027` (`bgSubtle`)
- **Partial progress (Levels 1–3):** Habit's pastel color at `22%`, `48%`, and `74%` opacity
- **Target met / exceeded (Level 4):** Habit's pastel color at `100%` opacity
- **Today outline:** Crisp `1.5px` `#F2EFE9` ring so today is unmistakable without breaking the calm palette

---

## 3. Architecture & Tech Stack

| Layer | Choice | Why |
| :--- | :--- | :--- |
| **Framework** | Flutter (Dart) | Single codebase for Android now and iOS later; smooth custom canvas rendering for heatmaps & charts. |
| **State Management** | Riverpod (`flutter_riverpod`) | Compile-safe, reactive, testable state across habits, journal snapshots, and live analytics filters. |
| **Local Database** | Drift (SQLite) | Type-safe relational SQLite queries, reactive streams, fast date-range aggregations for monthly & custom analytics, 100% offline-first. |
| **Navigation** | GoRouter (`go_router`) | Clean 4-tab navigation (`Habits`, `Ideas`, `Journal`, `Analytics`) + deep links to specific dates/habits. |
| **Charts & Visuals** | CustomPainter + `fl_chart` | Custom canvas for GitHub-style pastel heatmaps; smooth interactive line/bar/radial charts for the Analytics Dashboard. |
| **CI/CD & Cloud Builds** | GitHub Actions | Compiles signed Android `.apk` and `.aab` files on `ubuntu-latest` cloud runners without Android Studio ([GitHub Actions Flutter APK builds](https://github.com/marketplace/actions/builds-build-flutter-apk-and-create-github-release)). |

### Core Relational Data Model (SQLite / Drift)

- **`habits`**: `id`, `name`, `description`, `icon`, `color_hex`, `parameter_type` (`boolean` | `count` | `duration` | `scale`), `target_value`, `unit`, `frequency_json`, `archived`, `created_at`
- **`habit_logs`**: `id`, `habit_id` (FK), `log_date` (`YYYY-MM-DD`), `value` (double), `completed` (bool), `note` (nullable text), `updated_at` — unique index on `(habit_id, log_date)`
- **`idea_cards`**: `id`, `title`, `content`, `color_hex`, `tags_json`, `is_pinned`, `created_date` (`YYYY-MM-DD`), `created_at`, `updated_at`
- **`journal_entries`**: `id`, `entry_date` (`YYYY-MM-DD`, unique), `mood_score`, `title`, `body_markdown`, `included_snapshot_config_json`, `created_at`, `updated_at`

**Auto-Linked Journal & Analytics Queries:**
- **Daily Journal Snapshot:** Joins `habit_logs` (with `habits`) where `log_date = entry_date` and `idea_cards` where `created_date = entry_date`.
- **Analytics Engine:** Parameterized SQLite date-range aggregations (`BETWEEN start_date AND end_date`) computing completion percentages, parameter sums/averages, streak windows, mood trajectories, and habit-mood correlations in milliseconds offline.

---

## 4. Android 17 (API Level 37) Compatibility Checklist

Android 17 corresponds to **API level 37** ([API Levels](https://apilevels.com/)). All Android build configs and UI layouts must follow these requirements:

- [ ] **SDK & Gradle Configuration:** Set `compileSdk = 37` and `targetSdk = 37` in `android/app/build.gradle.kts` with an API-37-compatible Android Gradle Plugin (`8.9.0+` / `9.3.1`, per [Android 17 SDK setup](https://developer.android.com/about/versions/17/setup-sdk) and [Flutter Android 17 CI tracking](https://github.com/flutter/flutter/issues/189518)).
- [ ] **Mandatory Large-Screen Resizability:** Android 17 removes the opt-out for large-screen resizability ([Android 17 key changes](https://abinantony.io/blog/android-17-api-37-changes-to-act-on)). Use adaptive layouts so heatmaps, idea cards, journals, and analytics dashboards scale cleanly in portrait, landscape, split-screen, and foldable modes.
- [ ] **Edge-to-Edge Display:** Draw safely behind system status and navigation bars using `SafeArea` and transparent system bar styling.
- [ ] **Predictive Back Gesture:** Keep GoRouter/Navigator back handling compatible with Android's predictive back animations.
- [ ] **Privacy & Permissions:** Keep core data offline-first (zero unnecessary permissions); request runtime permissions contextually only when optional features (e.g., reminders) are enabled. Review full runtime rules in [Android 17 behavior changes](https://developer.android.com/about/versions/17/behavior-changes-17).

---

## 5. Zero-Android-Studio Development & Build Workflow

You do **not** need Android Studio or a USB-connected Android device to develop, test, or package Kanso.

### Local Development (Optional Lightweight Flutter SDK Only)
1. **Install Flutter SDK** (no Android Studio) to run `flutter analyze`, `flutter test`, and fast UI previews in Chrome (`flutter run -d chrome`) or macOS desktop.
2. **Verify Before Committing:** All Dart code, Drift schemas, analytics calculations, and widget tests are checked locally.

### Cloud Android Builds via GitHub Actions
1. **Continuous Integration (`.github/workflows/ci.yml`):** Runs on every push and pull request to `develop` or `main`:
   - `flutter pub get`
   - `dart format --output=none --set-exit-if-changed .`
   - `flutter analyze`
   - `flutter test`
2. **Android APK/AAB Release Pipeline (`.github/workflows/android-build.yml`):** Runs on `workflow_dispatch` (manual trigger) or version tags (`v*.*.*`):
   - Installs Flutter + Java on `ubuntu-latest` (Android SDK pre-installed on GitHub runners).
   - Builds `flutter build apk --release --split-per-abi` (for direct phone installation) and `flutter build appbundle --release` (for Google Play).
   - Uploads the `.apk` as a downloadable build artifact and attaches it to a GitHub Release.
3. **Device Testing:** Download the `.apk` from GitHub Releases directly onto your Android 17 phone to test touch feel, haptics, and edge-to-edge rendering.

---

## 6. Professional Git & GitHub Workflow

### Branching Strategy
- **`main`**: Always clean, tested, and releasable. Every release is merged via **squash merge (`git merge --squash`)** so `main` shows only one clean commit per phase/release (no intermediate fix or WIP commits). Tagged with semantic versions (`v0.3.0`, `v0.4.0`, `v1.0.0`).
- **`develop`**: Integration branch where completed feature branches are merged and verified.
- **Feature / Fix / CI Branches**: Short-lived branches created from `develop`:
  - `feat/<short-name>` (e.g., `feat/habit-heatmap`, `feat/idea-cards`, `feat/smart-journal`, `feat/analytics-dashboard`)
  - `fix/<short-name>`
  - `ci/<short-name>`
  - `docs/<short-name>`

### Commit Convention ([Conventional Commits](https://www.conventionalcommits.org/))
Every commit uses a structured prefix:
- `feat:` — New user-facing feature
- `fix:` — Bug fix
- `refactor:` — Code restructuring with no behavior change
- `test:` — Adding or updating tests
- `ci:` — GitHub Actions / build pipeline changes
- `docs:` — README, roadmap, or architecture documentation
- `chore:` — Dependencies, tooling, config

### Phase-by-Phase Rhythm & Push-on-Command Protocol
- For each phase: cut a feature branch from `develop` -> implement & test -> update `ROADMAP_AND_GUIDE.md` checkboxes, `README.md`, and `CHANGELOG.md` -> merge cleanly into `develop`.
- **Remote pushes (`git push`) to GitHub happen strictly on explicit user command.**

---

## 7. Phased Implementation Roadmap

### Phase 0 — Foundation & Repository Setup
- [x] Finalize app name (**Kanso**), package ID (`com.rasesh.kanso`), and original **Kanso Dark Pastel** theme
- [x] Define product architecture, analytics scope, and workflow guide (`ROADMAP_AND_GUIDE.md`)
- [x] Create living project `README.md`
- [x] Initialize Git (`main` + `develop`), `.gitignore`, and `CHANGELOG.md`
- [x] Scaffold Flutter project (`com.rasesh.kanso`) + clean feature-first folder structure (`lib/features/habits`, `lib/features/ideas`, `lib/features/journal`, `lib/features/analytics`, `lib/core`)
- [x] Configure Android 17 (`compileSdk = 37`, `targetSdk = 37`, `minSdk = 24`) and GitHub Actions CI + APK build workflows
- [ ] Connect GitHub remote URL and run first push (on your command)

### Phase 1 — Core Database & Kanso Design System
- [x] Set up offline SQLite (`sqflite`) schema for `habits`, `habit_logs`, `idea_cards`, and `journal_entries`
- [x] Implement **Kanso Dark Pastel** Material 3 theme, typography, surface tokens, and adaptive 4-tab navigation shell (`Habits`, `Ideas`, `Journal`, `Analytics`)
- [x] Build repository layer (`HabitRepository`, `IdeaRepository`, `JournalRepository`, `AnalyticsRepository`) with Riverpod providers and `sqflite_common_ffi` unit tests
- [x] Add cloud Android 17 (API 37) emulator integration-test workflow (`.github/workflows/android-emulator-test.yml`) and smoke test (`integration_test/app_test.dart`)

### Phase 2 — Multi-Parameter Habit Tracker
- [x] Create/Edit Habit sheet supporting Yes/No, Count, Duration/Measure, and Scale parameters + custom icon & pastel color
- [x] Daily habit list with one-tap check-off and quick increment/decrement controls
- [x] Custom-painted GitHub-style **Pastel Heatmap Grid** with 4-level opacity shading for partial progress
- [x] Interactive **Monthly Calendar** view with date selection and historical backfilling
- [x] **Per-Day Habit Notes** editor accessible on any habit for any date
- [x] Per-habit quick stats (current streak, best streak, 30-day completion rate, total completions)

### Phase 3 — Quick Idea Dumps (Card Board)
- [x] Fast-capture FAB / bottom sheet for creating pastel idea cards in under 2 seconds (autofocus, single-field capture, tag suggestions)
- [x] Adaptive 2/3-column grid & list view with pastel accents, tags, and Pinned/Others grouping
- [x] Instant search bar + dynamic tag filter chips + long-press quick actions + delete with Undo snackbar

### Phase 4 — Smart Daily Journal (Auto-Linked Context)
- [x] Date-indexed journal with interactive date picker, History timeline sheet, and calm auto-saving editor
- [x] Pastel 1–5 mood check-in selector + optional guided reflection prompt chips
- [x] **Automatic "Day Snapshot" card** at the top of each journal entry displaying:
  - Completed & partial habits for that date (with parameter values)
  - Any habit notes written on that date
  - All idea-dump cards captured on that date (tappable to preview)
- [x] Toggleable snapshot sections (`Habits` / `Ideas`) and 1-tap insert-summary action into reflection body

### Phase 5 — Smart Monthly & Custom Date-Range Analytics Dashboard
- [ ] **Smart Monthly Analysis** view with month switcher:
  - Overall monthly consistency score & completion ring
  - Habit-by-habit breakdown (completion rate, total/average parameter values, longest streak)
  - Mood trendline & simple **Mood vs. Habit** correlation insights (e.g., habits most linked to high-mood days)
  - Best day-of-week pattern chart & idea-dump/journal activity summary
- [ ] **Custom Date-Range Analysis** mode:
  - Quick presets (`7D`, `30D`, `90D`, `This Month`, `Custom Range`) + native range picker
  - Dynamic recalculation of all KPIs, charts, heatmap slice, and filtered notes/ideas digest
- [ ] Unit tests covering edge cases (leap years, partial ranges, zero-log habits, streak boundaries)

### Phase 6 — Polish, Android 17 QA & Release v1.0
- [ ] Responsive layout pass (portrait, landscape, split-screen/tablet resizability for Android 17)
- [ ] Local JSON backup export/import so your personal data is always portable
- [ ] Configure Kanso app icon, splash screen, and release signing secrets in GitHub Actions
- [ ] Tag `v1.0.0`, trigger cloud `.apk` build, and verify on an Android 17 device

### Phase 7 — Future Expansion (Post-v1.0)
- [ ] Home screen widgets for one-tap habit logging & mini pastel heatmaps
- [ ] Optional local reminder notifications
- [ ] iOS build pipeline via GitHub Actions (`macos-latest`) or Codemagic
- [ ] Optional encrypted cloud sync
