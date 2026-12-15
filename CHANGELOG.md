# Changelog

All notable changes to **Kanso** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.8.0] - 2026-12-15

Quick capture release (build plan phase 7, the last one).

### Added
- **Share to Kanso:** share text or a link from any app and pick Kanso. Dump it here opens with the text already filled in.
- **App-icon shortcuts:** long-press the Kanso icon for Dump an idea, Journal and Stamp book.
- **Home-screen widget "Kanso today":** shows how many of today's rituals are stamped and the seed of the day, with a red "+ Dump an idea" button. Tap the widget to open Today.

### Notes
- All three are built into the app itself: no new packages and still no internet permission.

### Tests
- 172 tests (up from 165): reading launch addresses, splitting shared text, today's ritual count for the widget, and opening Dump it here and the Journal tab from a launch.

## [1.7.0] - 2026-12-15

Journal and insights release (build plan phase 6).

### Added
- **Inner weather:** the journal asks "What was the weather inside you?" with Stormy, Rainy, Cloudy, Sunny and Rainbow, each in its own colour. Older moods carry over (Rough is now Stormy, Great is now Rainbow).
- **Day ticket:** a small ticket at the top of the journal shows how many rituals you stamped and ideas you dumped that day, with the day's weather.
- **Stamp book:** a month of journal days, each with its weather. See your stamps, your usual weather and your longest run in a row; tap a day to read a line from it and open it. Open it from the day ticket or the ⋮ menu.
- **Kanso score:** one number for the month (70% rituals done, 30% inner weather), a nature line like "Steady, like a slow river." and how it moved since last month.
- **What your days say:** plain sentences, such as which habit brings sunnier weather, your strongest and weakest weekday, and how many days you wrote.
- **Your ideas this month:** seeds, sprouts and blooms from the ideas you dumped.

### Changed
- The weekday rhythm bars use a natural dye per day in Kanso Ink. "Avg Mood" is now "Avg Weather".
- No database change: the weather is the same 1 to 5 score as before.

### Tests
- 165 tests (up from 150): stamp book month maths, score and sentences, the stamp book screen, the day ticket, and 200% text checks.

## [1.6.0] - 2026-12-15

Idea tickets release (build plan phase 5).

### Added
- **Dump it here:** save an idea in seconds. A title is enough; pick where your head was (Walk, Work, Commute, Shower, Bed) so you remember it later. It lands on the platform as a numbered ticket.
- **The ideas platform:** every idea is a ticket with its number, time, "from → to" line and stage holes. Tabs for Waiting (seeds), Growing (sprouts), Bloomed and All, with counts. Seeds left for 5 days or more show it in red.
- **Thinking time:** walk through waiting and growing tickets one by one. Answer "Why does it matter?", "Smallest next step" and "What could stop it?", connect ideas to each other, and punch a ticket forward from Seed to Sprout to Bloom.
- **Make it a ritual** turns an idea into a habit (name and why filled in). **Journal it** adds it to today's journal entry. **Let go** retires it, with Undo.
- The weekly Thinking time reminder now opens Thinking time when you tap it. Seed of the day on Today opens that idea in Thinking time.

### Changed
- Ideas show as tickets in one column (the grid view is gone). Tapping a ticket opens Thinking time; edit, pin, copy and delete are in the ⋮ menu.
- Database version 6: ideas get a stage, where your head was, Thinking time answers, links and an outcome. Existing ideas become seeds and keep their pins. Old backups still restore.

### Tests
- 150 tests (up from 138): ticket numbers, stage counts and tabs, the Thinking time queue, saving answers and links, Journal it text, the version 6 upgrade, and the new Ideas and Thinking time screens at 200% text.

## [1.5.0] - 2026-12-15

Reminders release (build plan phase 4).

### Added
- **Habit reminders:** give any habit a reminder time in its builder (Reminder row). It rings on the habit's days only, and stays quiet on a day the habit is already stamped or resting.
- **Weekly Thinking time:** Settings → Reminders can nudge you once a week (Sunday 10:00 by default) to sit with your saved ideas.
- **Settings → Reminders:** shows if notifications are off (with a Turn on button), the Thinking time day and time, and every habit that has a reminder.
- The habit detail screen shows the reminder time.

### Notes
- Reminders work fully offline. They use battery-friendly alarms, so one may arrive a few minutes late; no exact-alarm permission is needed.
- Kanso asks for notification permission the first time you set a reminder (Android 13 and newer). Reminders are set again after the phone restarts.
- Database version 5: habits get an optional reminder time. Existing habits have none. Old backups still restore.

### Tests
- 138 tests (up from 128): reminder plans (quiet once stamped or resting, habit days kept, archived habits skipped), stable reminder ids, the version 5 upgrade, and the Reminders settings page.

## [1.4.0] - 2026-12-15

Kanso Ink release: a new look built on paper, ink and a red seal, soft sounds, and a new Today screen (build plan phases 1 to 3).

### Added
- **Kanso Ink theme** (new default for fresh installs): Paper in light mode, Ink night in dark mode, one red seal colour, faint paper grain and brush-style serif headings. Kanso Pastel and Pure Monochrome are still there in Settings → Appearance.
- **Sound & feel** (Settings): four soft sounds (Tap, Stamp, Paper, Bell) with matching vibration, a switch for each, and buttons to hear them. When your phone is on silent or vibrate, Kanso vibrates instead of playing sound. Works offline.
- **New Today screen:** habits grouped into Morning, Day, Night and Anytime (the current part is open, the rest fold); a brush-circle day meter; a weekly nature note; **Seed of the day**, an older idea brought back so it isn't forgotten; a small bell when everything is stamped.
- **Stamp a habit done** with the square on its card (a red seal lands with a soft thud). Number habits get a `+1` / `+10` button; hold a card to open the log sheet or a note.
- **Rest days:** swipe a habit left to take a planned day off that keeps your streak (2 a month by default, adjustable per habit).
- **Habit builder:** start from 10 templates, choose when in the day it belongs, rest days a month, and 9 new natural colours (plus the 18 pastels).
- **Habit detail:** your "why" shown as a quote, the last 12 days as stamps, and rest days left this month.
- **Log sheet:** the number sits inside a brush-circle dial that fills toward your goal.

### Changed
- Bottom dock: Ideas uses a ticket icon, Journal a book; in Kanso Ink the `+` button is seal red.
- Today no longer shows a heatmap on each card (it is still on the habit detail screen). The layout switch button is gone.
- Database version 4: existing habits become "Anytime" with 2 rest days a month. Nothing is lost; old backups still restore.

### Tests
- 128 tests (up from 104): Kanso Ink contrast, rest-day streaks, the database upgrade, nature notes, seed of the day, sound rules for silent phones, and the new Today and Sound & feel screens.

## [1.3.0] - 2026-12-15

UX redesign release (roadmap Phase 9): calmer screens, the important thing first on each one, and better support for large text and TalkBack.

### Changed
- **Habits tab is now "Today"** (calendar icon). Today's habits come first; the category rings and Today's Read moved into a **Summary** section below the list, closed by default and remembered between visits.
- **Easier-to-read grey text:** the faint "muted" text color is darker in every theme and now meets the 4.5 : 1 contrast guideline.
- **Habit detail has three tabs:** Overview (that day's log and note, streaks, heatmap), Calendar (month view to fill in past days) and Notes (with a count). Edit, Archive and Delete moved into a ⋮ menu in the top bar.
- **Journal is editor-first:** mood, prompts and the writing area come first; Day Snapshot sits below, closed by default and remembered. Templates and Past entries moved into a ⋮ menu. Mood options are read out as "Mood: Good" by TalkBack and their labels are larger.
- **Ideas:** the search bar and tag chips stay at the top while cards scroll. Every card has a ⋮ button that opens the same actions as long-press (pin, color, copy, delete). Grid cards grow with large text sizes.
- **Analytics:** each chart now has a one-line summary above it (for example "Strongest on Mondays at 90%, lightest on Saturdays at 10%"), which TalkBack also reads. The consistency score is announced, and the period switcher is a simple Month / Custom range control.
- **Settings is a short list** of four pages: Appearance (theme, light/dark, font, app icon), Data & backup, Archived habits (with a count) and About & privacy (including Reset all data).
- **Accessibility:** small text across the app is now at least 12sp (including the bottom dock labels and section headings). Heatmaps tell TalkBack how many days were logged, the month picker's arrows have labels, and the calendar's month arrows have full 48dp touch areas.

### Fixed
- Nothing spills out of its box at 200% text size on Today, Habit detail, Journal, Ideas, Analytics or the bottom dock (category rings, Today's Read, calendar, editor footer, Day Snapshot chips, weekday bars, month labels).

### Tests
- 104 tests (up from 83): contrast of every text color in all four palettes, chart summary sentences, and phone-size 200% text checks for each redesigned screen.

## [1.2.0] - 2026-12-15

Restructure release: the app looks and works the same, but the code is organised like a production codebase (roadmap Phase 8).

### Changed
- **Feature-first structure:** every feature now has `controllers/`, `screens/` and `widgets/` folders; the five biggest screen files went from 739–1,452 lines to 102–375.
- **Shared design kit:** design tokens (`kanso_tokens.dart`) and shared components in `lib/core/ui/` (cards, icon buttons, sheets, chips, empty states, section headers, progress ring). Habits and Ideas empty states, filter chips and top buttons now use them (small visual tweaks: 48dp tap targets, rounded chips, filled "Reset filters" / "Clear filters" buttons).
- **Route constants:** all paths in `KansoRoutes`; shell, pill dock and quick-capture sheet live in `core/router/shell/`.
- **Database upgrades in their own files** under `core/database/migrations/` (schema unchanged, still version 3).

### Fixed
- **Journal date header** no longer overflows on narrow phones.
- **Backup "Merge" restore no longer deletes habit logs.** Merging a backup used to erase any log of a habit that was in the backup but newer than it (for example, days logged after the backup was made). Existing logs are now kept.
- **Dates stay correct across daylight-saving changes.** Streaks, the week strip, the heatmap, Journal previous/next day, analytics ranges and "Yesterday" labels could skip or repeat a day in time zones that change their clocks. Day maths now uses calendar days.

### Build
- Switched to Flutter's standalone `material_ui` package (Material widgets moved out of the Flutter SDK). No visible change.
- GitHub CI now fails on any analyzer notice (`--fatal-infos`).

### Tests
- Test suite grew to 83 tests mirroring `lib/`, including unit tests for dates, streaks, analytics date ranges (leap years, partial ranges, habits with no logs, best weekday, mood insight), backup export/import round-trips, and database upgrades.

### Documentation
- Added second codebase audit (2026-12-15) to `Audit.md`.
- Added the v1.2 target folder layout, size and design-system rules to `AGENTS.md`.
- Added the redesign spec (tokens, components, per-screen plan, accessibility checklist) to `DESIGN.md`.
- Corrected outdated facts in `README.md` and `ROADMAP_AND_GUIDE.md` (database is `sqflite`, not Drift; no chart package; current status and theme styles).

## [1.1.1] - 2026-12-03

### Changed & Improved
- **Architecture Hardening:** Extracted `PreferencesRepository` for `AppearanceController`, moved universal quick-capture out of `app_router.dart` into `lib/core/widgets/quick_capture_sheet.dart`, and moved habit filter/sort state and helpers into `habits_controller.dart` with unit test coverage.
- **Responsive Layout & Overflow Resilience:** Added `ConstrainedBox(maxWidth: 760)` to `JournalScreen`, `AnalyticsScreen`, and `HabitDetailScreen`; replaced all `MediaQuery.of(context)` calls with granular `MediaQuery.sizeOf` / `MediaQuery.viewInsetsOf`; upgraded grids to `SliverGridDelegateWithMaxCrossAxisExtent`; and made quick-action bottom sheets `isScrollControlled: true` with bounded scrolling.
- **Static Analysis & Engineering Docs:** Added `await_only_futures`, `use_super_parameters`, `avoid_catching_errors`, `analyzer: exclude`, and `formatter: page_width: 80` to `analysis_options.yaml`; added `AGENTS.md` and `Audit.md`; and upgraded GitHub Actions workflows to `actions/checkout@v5`.

## [1.1.0] - 2026-11-29

### Added
- **5 Unique 100% Offline-Bundled Fonts:** Bundled `Outfit` (*Kanso Geometric*), `Bricolage Grotesque` (*Bricolage*), `Fraunces` (*Editorial Serif*), `Syne` (*Studio Avant*), and `JetBrains Mono` (*Instrument Mono*) directly inside `assets/fonts/` and applied via `ThemeData.fontFamily` (removing `google_fonts` so all 5 fonts apply instantaneously offline in release APKs).
- **Dynamic Android App Icon Switcher (8 Styles):** Select **Kanso Classic**, **Obsidian Ink**, **Alabaster Paper**, **Matcha**, **Powder Sky**, **Lavender**, **Warm Peach**, or **Blush Rose** in Settings (`<activity-alias>` + Kotlin `MethodChannel`).
- **18 Curated Pastel Colors (3×6 Grid):** Expanded habit & idea color pickers to 3 full rows of 6 balanced pastel tones.
- **Daily Rhythm & Precision Upgrades:**
  - Horizontal **7-day week strip**, **Habit Categories** (SQLite v3 migration), thin-stroke **Category Progress Rings**, **Offline "Today's Read" pulse card**, and floating **Undo** toasts on `HabitsScreen`.
  - Precision watch-style **Radial Tick-Mark Consistency Dial (`0–100`)** on `AnalyticsScreen`.
  - **Structured Journal Entry Templates** (*Check-in, Sort thoughts, Decision, Reflection, Free writing*) and quick `Aa` font-cycle button in `JournalScreen`.
  - **Universal `+` Quick-Action Launcher** right inside the floating pill dock.

## [1.0.0] - 2026-11-29

### Added
- **Phase 7 — Impeccable UI/UX Redesign (Themes, Monochrome, 5 Fonts, Filter & Settings):**
  - Documented full design system in `DESIGN.md`.
  - Dual-world theming (`KansoPalette` `ThemeExtension` + SQLite v2 `app_preferences` persistence): **Kanso Pastel** (airy Light + calm Dark) and **Pure Monochrome** (pure Black & White Light + full inverted OLED Dark), each with **Auto (Device)**, **Light**, and **Dark** brightness modes.
  - **5 Curated Font Styles** (`google_fonts`): **Kanso Sans** (`Plus Jakarta Sans`), **Clean UI** (`DM Sans`), **Calm Reader** (`Lexend`), **Journal Serif** (`Lora`), and **Studio Grotesk** (`Space Grotesk`) with live preview swatches in Settings.
  - Floating pill bottom navigation dock (`_FloatingPillNavBar`) on phones and theme-aware `NavigationRail` on wide screens.
  - Redesigned `HabitsScreen` with circular top-bar **Settings**, **Filter & Sort** sheet (status, tracking type, sort order), compact/heatmap layout toggle, Editorial lowercase editorial greeting, pastel-wash habit cards, and segmented circular `+` progress buttons opening the rich `showHabitLogSheet`.
  - Upgraded `HabitDetailScreen`, `HabitHeatmapGrid` (month/weekday labels + monochrome ramp), and `HabitMonthlyCalendar` (inline counts, progress underlines, 3-line note badges, long-press notes, Today/month control bar, and chronological Notes feed).
  - Added offline **Daily Reflection** quote card in `JournalScreen` and numbered privacy principles in `SettingsScreen`.
- **Phase 6 — Local JSON Backup/Restore, Settings & v1.0 Polish:**
  - Offline `BackupService` with schema-versioned JSON export, local timestamped `.json` snapshots, clipboard export, and atomic SQLite Merge/Replace restore with validation.
  - `SettingsScreen` (`/settings`) featuring Data Archive overview, Backup & Restore controls, Saved Backups manager, Archived Habits restore list, About Kanso v1.0.0, and double-confirmed Reset All Data.
  - Archive action in `HabitDetailScreen` to pause habits without losing historical analytics.
  - Round-trip JSON backup/restore unit tests (`kanso_repositories_test.dart`) and `SettingsScreen` widget test coverage.

## [0.6.0] - 2026-11-29

### Added
- **Phase 5 — Smart Monthly & Custom Date-Range Analytics Dashboard:**
  - Upgraded `DateRangeAnalytics` & `AnalyticsRepository` with weekday completion averages, daily mood series, and automatic **Mood-vs-Habit** correlation insights (`HabitMoodInsight`).
  - Built `AnalyticsController` supporting **Monthly Analysis** (with interactive Year/Month picker) and **Custom Range** (`7D`, `14D`, `30D`, `90D`, `YTD`, plus native `showDateRangePicker`).
  - Built custom-painted Kanso Dark Pastel charts (`ConsistencyRing`, `DailyTrendChart`, `WeekdayRhythmChart`), Smart Insight banner, KPI tiles, and per-habit breakdown cards with parameter totals & averages.
- **Phase 4 — Smart Daily Journal (Auto-Linked Context):**
  - `JournalController` loading date-indexed `DailyJournalSnapshot` (joining habits, habit notes, and idea cards automatically) plus journal history.
  - `DaySnapshotCard` displaying completed/partial habit pills, quoted per-day habit note callouts, tappable idea-card previews, persisted visibility toggles, and 1-tap insert-summary into the journal body.
  - `JournalScreen` with interactive date picker, History timeline sheet, pastel 1–5 mood check-in, guided reflection prompt chips, word counter, and 800ms debounced auto-save.
- **Phase 3 — Quick Idea Dumps (Card Board):**
  - `IdeasController` with instant search across title/content/tags, dynamic tag filtering, grid/list toggle, and undoable delete restore.
  - Fast-capture `showIdeaFormSheet` with autofocus, single-field capture (optional title), inline tag creation & existing-tag suggestions, pin toggle, and pastel swatches.
  - `IdeasScreen` featuring Pinned/Others grouping, adaptive 2/3-column grid & list views, instant search pill, tag filter chips, long-press quick actions (pin, copy, recolor, delete), and Undo delete `SnackBar`.
- **Phase 2 UX Upgrades:**
  - Interactive Year, Month & Date selection (`showDatePicker` on `HabitsScreen` + Year/Month grid picker dialog on `HabitMonthlyCalendar`).
  - One-tap Register / Unregister check button for all habit types on both `HabitsScreen` and `HabitDetailScreen`.
  - Predefined parameter preset chips per tracking type (`Count`, `Duration`, `1–5 Scale`) in `showHabitFormSheet`.
  - Keyboard-first custom value entry dialog (`showCustomValueDialog`) and accelerating long-press `-` / `+` buttons (`HabitValueControls`), plus auto-width responsive heatmaps.

### Fixed
- Granted `contents: write` permission in `.github/workflows/android-build.yml` for GitHub Release publishing.

### Added
- **Phase 2 — Multi-Parameter Habit Tracker UI:**
  - `HabitsScreen` with date switcher, daily completion summary, responsive 1-column/2-column adaptive cards, quick check-off and numeric steppers, and embedded pastel heatmaps.
  - Custom-painted GitHub-style `HabitHeatmapGrid` with 4-level pastel opacity shading and today ring highlight.
  - `showHabitFormSheet` supporting Yes/No, Count, Duration, and 1–5 Scale parameters, pastel color swatches, and 12 curated icons.
  - `HabitDetailScreen` with current/best streak & 30-day rate stats, 26-week heatmap, interactive `HabitMonthlyCalendar` backfilling, and per-day `showHabitNoteSheet` editor.
  - Streak calculator unit test and updated SQLite-backed widget & Android 17 integration tests.

## [0.2.0] - 2026-11-28

### Added
- **Cloud Android 17 Emulator Testing:** `.github/workflows/android-emulator-test.yml` and `integration_test/app_test.dart`.
- **Phase 1 Core Data Layer (`sqflite` offline SQLite):** Relational schema v1 (`habits`, `habit_logs`, `idea_cards`, `journal_entries`), domain models, all 4 repositories, Riverpod providers, and `sqflite_common_ffi` unit tests.

## [0.1.0] - 2026-11-28

### Added
- Phase 0 project scaffolding for **Kanso** (`com.rasesh.kanso`), Kanso Dark Pastel theme, 4-tab adaptive shell, Android 17 (API 37) Gradle config, and GitHub Actions CI/APK workflows.

## [0.0.1] - 2026-11-28

### Added
- Complete phased roadmap (`ROADMAP_AND_GUIDE.md`) and living `README.md`.
