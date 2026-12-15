# Kanso — Agent & Engineering Guidelines (`AGENTS.md`)

This file is the authoritative instruction set for AI coding agents (Gemini, Claude Code, Codex, Cursor, and other `AGENTS.md`-compatible tools) working on **Kanso** (`com.rasesh.kanso`).

---

## 1. Model Routing Policy (Efficiency & Quality)

Use the right model tier for each phase of work:

| Task Type | Model | Scope |
| :--- | :--- | :--- |
| **Planning & Audits** | **NEON** | Architecture planning, feature specs, design reviews, codebase audits, `Audit.md` updates, and release readiness checks |
| **Implementation** | **Hydrogen** | All code implementation, UI building, refactoring, bug fixes, test authoring, and documentation edits |

---

## 2. Project Snapshot & Core Constraints

- **App:** Kanso (`com.rasesh.kanso`) — offline-first personal Habit Tracker, Quick Idea Dumps, Smart Daily Journal, and Self-Analytics Dashboard.
- **Target Platform:** Android 17 first (API level 37: `compileSdk = 37`, `targetSdk = 37`, Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`). iOS support planned later.
- **Zero-Android-Studio Workflow:** All `.apk` and `.aab` builds run in **GitHub Actions CI/CD** (`.github/workflows/ci.yml` and `.github/workflows/android-build.yml`). Do not assume Android Studio or a USB-connected device is available locally.
- **100% Offline-First:**
  - `AndroidManifest.xml` must **never** add `android.permission.INTERNET`.
  - All persistence is local SQLite (`sqflite` + `sqflite_common_ffi` for tests, currently `schemaVersion = 6`).
  - All typography families are bundled offline in `assets/fonts/`: the 5 user-selectable fonts (`Outfit`, `BricolageGrotesque`, `Fraunces`, `Syne`, `JetBrainsMono`) plus `ShipporiMincho` (Kanso Ink headings, subset to English letters). Never re-introduce runtime font downloads.
  - Sounds are 4 bundled `.ogg` files in `assets/sounds/`, played natively through the `com.rasesh.kanso/feel` `MethodChannel` (SoundPool + Vibrator, `VIBRATE` permission only).
  - Reminders are native too: `com.rasesh.kanso/reminders` `MethodChannel` → `KansoReminders.kt` (AlarmManager inexact `setAndAllowWhileIdle`, no exact-alarm permission; `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED`). Flutter sends the full list via `reminderSyncProvider` whenever habits or Thinking time change.
  - Share, shortcuts and home widget are native as well (no plugins): `MainActivity` turns shared `text/plain` into the route `/capture/idea?text=…`, `KansoShortcuts.kt` publishes dynamic launcher shortcuts, and `KansoWidget.kt` (an `AppWidgetProvider`, layout `res/layout/kanso_widget.xml`) gets today's numbers over the `com.rasesh.kanso/widget` channel from `homeWidgetSyncProvider`. Every launch route goes through `takeLaunchRoute` and `KansoLaunchAction` in Flutter.
  - All 8 switchable Android adaptive launcher icons run natively via `<activity-alias>` in `AndroidManifest.xml` and the `com.rasesh.kanso/app_icon` Kotlin `MethodChannel`.

---

## 3. Non-Negotiable Rules

1. **Zero External Reference Names:**
   - **Never** mention external reference or inspiration app names anywhere in Kanso's source code, comments, UI labels, filenames, Android XML/Kotlin, tests, documentation (`README.md`, `DESIGN.md`, `CHANGELOG.md`, `AGENTS.md`, `Audit.md`), or Git commit messages.
   - Always use Kanso's original naming and terminology.
2. **UX-First Engineering:**
   - Design every flow to be simple, direct, logical, thumb-friendly, and free of friction before writing code.
3. **Theme Fidelity (three styles):**
   - Every screen, card, dialog, and bottom sheet must work cleanly in **Kanso Ink** (Paper light `#F2EDE3` & Ink night dark `#15130F`, red seal, natural dyes; the default), **Kanso Pastel** (airy Light & dark ink `#0D0E11` Dark, 18 pastel accents) and **Pure Monochrome** (`#FFFFFF`/`#000000` with full Light, Dark, and System inversion).
   - **English only:** no Japanese words or characters anywhere in the UI, even in Kanso Ink.
   - Always read semantic tokens from `context.kanso` (`KansoPalette`) — never hardcode raw colors in widgets.
4. **Mandatory Dart 3.7 Formatting Before Every Commit:**
   - Always format before committing so GitHub Actions `dart format --output=none --set-exit-if-changed` passes:
     ```bash
     "$HOME/flutter/bin/cache/dart-sdk/bin/dart" format --language-version=3.7 lib test integration_test
     ```

---

## 4. Structural & Architectural Guidelines

### Directory Layout (target for v1.2 — see `ROADMAP_AND_GUIDE.md` Phase 8)
Follow Kanso's feature-first layered architecture. Folders marked *(new)* do not
exist yet; create them as part of the Phase 8 restructure, one feature at a time.

```text
lib/
├── main.dart                # Starts the app; nothing else
├── app/                     # Root MaterialApp.router wiring
├── core/
│   ├── backup/              # Offline JSON backup/restore service
│   ├── database/            # KansoDatabase, PreferencesRepository
│   │   └── migrations/      # (new) One file per schema version step
│   ├── providers/           # Central Riverpod DI wiring
│   ├── router/
│   │   ├── app_router.dart  # Route table only
│   │   ├── kanso_routes.dart# Route path constants (KansoRoutes)
│   │   └── shell/           # Shell scaffold, pill dock, nav rail, quick-capture sheet
│   ├── theme/               # KansoPalette, KansoTheme, KansoAppearance
│   │                        # + kanso_tokens.dart: KansoSpace, KansoRadius,
│   │                        #   KansoIconSize, KansoMotion
│   ├── ui/                  # Shared design-system widgets: KansoCard,
│   │                        #   KansoIconButton, showKansoSheet, KansoEmptyState…
│   │                        #   Feature-agnostic only: never imports lib/features/.
│   │                        #   Import everything via kanso_ui.dart.
│   └── utils/               # Shared pure utilities (e.g. DateKey)
└── features/
    └── <feature>/           # habits, ideas, journal, analytics, settings
        ├── domain/          # Immutable models & pure logic (no Flutter imports)
        ├── data/            # Repositories encapsulating SQLite access
        └── presentation/
            ├── controllers/ # (new) Riverpod *Controller / providers
            ├── screens/     # (new) *Screen widgets, one per route
            └── widgets/     # Feature-only cards, sheets, dialogs, painters

test/                        # Mirrors lib/ exactly
├── helpers/                 # (new) In-memory DB, pumpKansoApp(), fakes
├── core/
└── features/<feature>/{domain,data,presentation}/
```

### Size & Naming Rules
- **File size:** a screen file stays under ~400 lines, any other widget file
  under ~300. Past that, extract widgets into `presentation/widgets/`.
- **One public widget per file**, file named after it in `snake_case`.
- **Routes:** never type a path string like `'/habits'` in a widget; use the
  constants in `kanso_routes.dart`.
- **Domain stays pure:** `domain/` files import only Dart (no `package:flutter`),
  so they are fast to unit-test.

### Design-System Rules (details in `DESIGN.md` Part II)
- No `Color(0x…)`, `fontSize:`, or raw spacing/radius numbers inside
  `lib/features/`. Use `context.kanso`, `Theme.of(context).textTheme`, and the
  `kanso_tokens.dart` scales.
- Use the shared `lib/core/ui/` components before writing a new card, sheet,
  icon button, chip or empty state.
- Every icon-only control has a `tooltip`; every custom painter exposes a
  `Semantics` label.

### Layering Rules
- **Views stay lean:** Keep business logic, filtering, sorting, and streak calculations in Riverpod controllers (`*Controller`) or pure domain helpers — not inside `State` classes.
- **Single data boundary:** All SQLite reads/writes go through `*Repository` classes injected via `lib/core/providers/kanso_providers.dart`. UI controllers (including appearance/preferences) must not query `KansoDatabase.raw` directly.
- **Router stays routing-only:** Keep modal flows and domain mutations out of `app_router.dart`; extract shared sheets to dedicated presentation widgets.
- **Component granularity:** Keep screen files focused by extracting reusable cards, sheets, and dialogs into each feature's `presentation/widgets/` folder.

### Static Analysis Standards
- Keep `strict-casts: true`, `strict-inference: true`, and `strict-raw-types: true` enabled in `analysis_options.yaml`.
- Import Material widgets from `package:material_ui/material_ui.dart`, never the deprecated `package:flutter/material.dart`.
- CI runs `flutter analyze --fatal-infos`: even an *info* fails the build.
- Maintain **zero** analyzer infos/warnings/errors and avoid `// ignore:` suppressions unless strictly justified.
- Never silently drop futures (`unawaited_futures` is enforced — wrap fire-and-forget async calls in `unawaited(...)`).

### Responsive & Overflow Resilience
- **Never lock screen orientation** (no `screenOrientation` in `AndroidManifest.xml`, no `SystemChrome.setPreferredOrientations`).
- **Adapt to window size, not device type or orientation:** Use `LayoutBuilder` / `SliverLayoutBuilder` and `MediaQuery.sizeOf(context)` / `MediaQuery.viewInsetsOf(context)` (avoid broad `MediaQuery.of(context)` and `OrientationBuilder`).
- **Constrain wide screens:** Wrap primary `ListView` / content columns in `Center` + `ConstrainedBox(maxWidth: 680–760)` so tablets and landscape windows stay readable.
- **Prevent modal sheet overflows:** Every `showModalBottomSheet` must use `isScrollControlled: true`, cap height (`MediaQuery.sizeOf(context).height * 0.85`), and wrap its body in `Flexible(child: SingleChildScrollView(...))` so it passes `800×600` test and landscape viewports cleanly.
- **Flexible grids:** Prefer `SliverGridDelegateWithMaxCrossAxisExtent` over rigid column counts and avoid overly tight fixed `mainAxisExtent` values that clip under large accessibility text scales.

---

## 5. Git Management & Release Workflow

1. **Branching:**
   - Do all feature work, refactors, and fixes on a branch off `develop` (e.g. `feature/<name>` or `fix/<name>`), then merge into `develop`.
   - **Never** commit directly to `main`.
2. **CI Verification Gate (Mandatory):**
   - Push changes to `develop` first and wait until GitHub Actions CI (**Format, Analyze & Test**) is **100% green** on `develop`.
   - Do **not** touch `main` or create a release tag until the user confirms CI is green on `develop`.
3. **Spotless `main` & Releases:**
   - Once `develop` is verified green and approved, **squash-merge** `develop` onto `main` as **1 clean release commit**:
     ```text
     release(vX.Y.Z): concise summary of user-facing changes
     ```
   - Create an annotated tag `vX.Y.Z` on that commit and verify `git diff develop main --stat` is empty.
4. **Ask Before Pushing or Running GitHub CLI (`gh`) Commands:**
   - GitHub CLI (`gh`) is installed locally, and agents may run `git push` or `gh` commands **only after asking the user for explicit confirmation first**.
   - Never push to `develop`, `main`, or release tags silently without user approval.
5. **Release APK Delivery:**
   - Pushing tag `vX.Y.Z` triggers `.github/workflows/android-build.yml`, which publishes the direct, unzipped **`Kanso-vX.Y.Z.apk`** (plus `app-release.aab`) under **GitHub Releases → Assets**. Always direct the user to Releases, not the zipped Actions artifacts tab.

---

## 6. Living Documentation

Keep these root docs accurate as the app evolves:
- `README.md` — Project overview, features, and build/install guide.
- `ROADMAP_AND_GUIDE.md` — Product vision, architecture, workflow, and the phased roadmap (tick boxes as work lands).
- `DESIGN.md` — Visual system, tokens, themes, typography, and UX conventions (Part II = v1.2 redesign spec).
- `CHANGELOG.md` — User-facing release history per version tag.
- `Audit.md` — Architecture, static analysis, and responsive layout audit findings and fix tracker.
