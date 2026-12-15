# Kanso — Design System (`DESIGN.md`)

> Crafted for **Kanso** (`com.rasesh.kanso`) — an offline-first Android 17 (API 37) habit tracker, quick idea board, daily journal, and self-analytics app.
> Visual direction pairs airy tactile habit tracking with calm monochrome editorial restraint and precision instrumentation.

## 1. Design Principles

- **Calm clarity over decoration:** Generous whitespace, crisp 1px borders, subtle surface contrast, zero muddy gradients.
- **One-thumb Android ergonomics:** Primary actions sit in natural thumb zones; circular top-bar utilities (Settings, Filter, View, Add) maintain 44–48dp hit targets.
- **True dual-world theming:** Every component consumes semantic tokens from `context.kanso` (`KansoPalette` `ThemeExtension`) — zero hardcoded light/dark colors.
- **Strict monochrome fidelity:** When **Pure Monochrome** is active, every habit accent, heatmap ramp, progress ring, mood pill, and chart bar deterministically maps to pure black/white luminance steps with zero chromatic leakage.

## 2. Three Theme Styles × Three Brightness Modes

Users choose **Theme Style** (`Kanso Ink`, `Kanso Pastel` or `Pure Monochrome`) independently from **Appearance Mode** (`Auto (Device)`, `Light`, or `Dark`). Kanso Ink is the default for new installs (v1.4.0); see Part III.

| Palette | Canvas | Card Surface | Subtle Surface | Hairline Border | Primary Ink | Secondary Ink | Muted Ink |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Kanso Pastel · Light** | `#F6F6F4` | `#FFFFFF` | `#EFEFEA` | `#E6E6E0` | `#121316` | `#636872` | `#9CA1AA` |
| **Kanso Pastel · Dark** | `#0D0E11` | `#15171C` | `#1D2027` | `#282C35` | `#F2EFE9` | `#9A9FA8` | `#5E6470` |
| **Pure Monochrome · Light** | `#F5F5F5` | `#FFFFFF` | `#EBEBEB` | `#DFDFDF` | `#000000` | `#595959` | `#8E8E8E` |
| **Pure Monochrome · Dark** | `#000000` | `#0E0E0E` | `#1A1A1A` | `#2A2A2A` | `#FFFFFF` | `#A3A3A3` | `#6E6E6E` |
| **Kanso Ink · Paper** | `#F2EDE3` | `#FBF8F2` | `#E9E2D4` | `#DDD4C3` | `#1B1A17` | `#57503F` | `#615A4A` |
| **Kanso Ink · Ink night** | `#15130F` | `#1F1C17` | `#2A261F` | `#3A342A` | `#F2EDE3` | `#B5AC9C` | `#A0978A` |

### Monochrome Accent & Heatmap Ramp
- In **Pure Monochrome Light**, completed tiles, active rings, and primary CTAs use pure `#000000` (with `#FFFFFF` foreground) and 4-step ink opacity ramps (`0.16`, `0.38`, `0.68`, `1.0`).
- In **Pure Monochrome Dark**, everything inverts cleanly to pure `#FFFFFF` (with `#000000` foreground) and 4-step white luminance ramps (`0.22`, `0.44`, `0.72`, `1.0`).

## 3. Five Offline-Bundled Font Styles (`KansoFontStyle`)

All 5 open-source (OFL) fonts are bundled directly inside `assets/fonts/` for instant offline switching:

1. **Kanso Geometric (`Outfit`)** — Default. Clean geometric sans with calm modern poise.
2. **Bricolage (`Bricolage Grotesque`)** — Expressive humanist neo-grotesk with distinctive personality.
3. **Editorial Serif (`Fraunces`)** — Warm optical-size serif giving daily journals and reflections a printed notebook feel.
4. **Studio Avant (`Syne`)** — Wide architectural display/UI typeface.
5. **Instrument Mono (`JetBrains Mono`)** — Crisp precision monospace tailored for streaks, numbers, and Pure Monochrome mode.

## 4. Signature UI Patterns

- **Floating Pill Dock:** Rounded floating bottom navigation pill with a universal `+` quick-capture launcher on phones; adaptive `NavigationRail` on tablets/foldables (`>= 720dp`).
- **Tactile Habit Cards & 18-Pastel Palette:** Subtle pastel card wash (Light Pastel) or crisp framed card (Dark / Pure Monochrome), 3×6 pastel color picker, segmented circular `+` progress button for numeric habits, squircle `✓` button for Yes/No habits, 7-day week strip, category progress rings, and offline "Today's Read" pulse card.
- **Interactive Habit Detail:** Month + weekday labeled heatmap, streak & cadence pills, monthly calendar with inline counts, progress underlines, top-right 3-line note indicator, long-press-to-add-note, rich numeric log bottom sheet, and chronological Notes feed.
- **Editorial Journal & Precision Analytics:** Structured journal entry templates (*Check-in, Sort thoughts, Decision, Reflection, Free writing*), offline Daily Reflection quote card, numbered privacy principles (`01.`–`03.`), and watch-style `0–100` radial tick-mark consistency dial.
- **8 Switchable Launcher Icons:** Kanso Classic, Obsidian Ink, Alabaster Paper, Matcha, Powder Sky, Lavender, Warm Peach, and Blush Rose.

---

# Part II — v1.2 Redesign Specification

> **Status:** Planned (2026-12-15). Nothing in Part II is in the code yet.
> Sections marked **Proposed — needs Rasesh's yes** change tokens or product
> behavior and must not be implemented until approved (see `CLAUDE.md`).
> The two theme styles, three brightness modes, 18 pastels and 5 bundled fonts
> above stay exactly as they are.

## 5. Redesign Goals

1. **Today first, in one thumb reach.** The most common job (log today's habits)
   needs zero scrolling and at most one tap per habit.
2. **One visual system.** Every spacing, radius, font size, icon size and
   animation comes from a named token, so screens feel like one app.
3. **Readable for everyone.** Text meets WCAG AA contrast, works at 200% system
   font size, and every control is usable with TalkBack.
4. **Less on screen at once.** Each screen has one clear job; secondary
   information moves behind a tap (progressive disclosure).

## 6. Design Tokens (code: `lib/core/theme/kanso_tokens.dart`)

Today the code uses ~15 different spacing values (incl. 6, 10, 14, 18, 22),
~20 font sizes (incl. 9.5–11.5) and ~15 corner radii. v1.2 replaces raw numbers
in feature code with these tokens.

### 6.1 Spacing — 4dp base, 8dp rhythm (`KansoSpace`)
| Token | dp | Use |
| :--- | :--- | :--- |
| `xxs` | 4 | Icon ↔ label gap, chip internals |
| `xs` | 8 | Between related items in a row/column |
| `sm` | 12 | Card inner gaps, list item vertical padding |
| `md` | 16 | Screen side gutter (phone), card padding |
| `lg` | 24 | Between sections; side gutter on ≥ 600dp |
| `xl` | 32 | Between major screen regions |
| `xxl` | 48 | Empty-state and hero spacing |

### 6.2 Corner Radius (`KansoRadius`)
| Token | dp | Use |
| :--- | :--- | :--- |
| `sm` | 8 | Chips, heatmap tiles, small inputs |
| `md` | 12 | Buttons, text fields, list tiles |
| `lg` | 16 | Cards |
| `xl` | 24 | Bottom sheets (top corners), dialogs |
| `pill` | 999 | Nav dock, pills, segmented controls |

### 6.3 Type Scale (Material 3 `TextTheme` roles)
Feature code uses `Theme.of(context).textTheme.<role>` only, never `fontSize:`.

| Role | Size / line height | Use |
| :--- | :--- | :--- |
| `displaySmall` | 32 / 40 | Big numbers (score dial, streak count) |
| `headlineSmall` | 24 / 32 | Screen titles |
| `titleLarge` | 20 / 28 | Sheet and dialog titles |
| `titleMedium` | 16 / 24 | Card titles, habit names |
| `bodyLarge` | 16 / 24 | Journal editor, long text |
| `bodyMedium` | 14 / 20 | Default body text |
| `labelLarge` | 14 / 20 | Buttons, tabs |
| `labelMedium` | 12 / 16 | Chips, captions, metadata |

**Minimum size is 12sp.** The 31 places that use 9.5–11.5sp today move to `labelMedium`.

### 6.4 Icon Sizes (`KansoIconSize`)
`sm` 16 (inline with text) · `md` 20 (in chips/buttons) · `lg` 24 (standalone,
nav). Every tappable icon sits inside a **48×48dp** hit area.

### 6.5 Motion (`KansoMotion`)
| Token | Duration | Curve | Use |
| :--- | :--- | :--- | :--- |
| `fast` | 150ms | `easeOut` | Press feedback, check toggles |
| `medium` | 250ms | `easeInOutCubic` | Expand/collapse, tab content swap |
| `slow` | 400ms | `easeOutCubic` | Sheet entrance, progress ring fill |

Exits use the next-faster duration. When
`MediaQuery.disableAnimationsOf(context)` is true, use `Duration.zero`.

### 6.6 Text Contrast — **Decided 2026-12-15: muted ink darkened everywhere**
Measured on 2026-12-15 against the card surface:

| Palette | Secondary ink | Muted ink |
| :--- | :---: | :---: |
| Kanso Pastel · Light | 5.6 : 1 ✅ | 2.6 : 1 ❌ |
| Kanso Pastel · Dark | 6.7 : 1 ✅ | 3.0 : 1 ❌ |
| Pure Monochrome · Light | 7.0 : 1 ✅ | 3.3 : 1 ❌ |
| Pure Monochrome · Dark | 7.7 : 1 ✅ | 3.8 : 1 ❌ |

WCAG AA needs 4.5 : 1 for normal text. Muted ink is used for real text in ~36
places. Two options:
- **A (no token change):** muted ink only for placeholders, disabled states and
  decoration; all readable text uses secondary ink.
- **B (token change):** darken/lighten each muted ink until it reaches 4.5 : 1.

**Decision (Rasesh, 2026-12-15):** darken muted ink everywhere (the token
change). New muted inks reach ≥ 4.5 : 1 on canvas, card and subtle surfaces:

| Palette | Old muted | New muted |
| :--- | :---: | :---: |
| Kanso Pastel · Light | `#9CA1AA` | `#666B74` |
| Kanso Pastel · Dark | `#5E6470` | `#838995` |
| Pure Monochrome · Light | `#8E8E8E` | `#696969` |
| Pure Monochrome · Dark | `#6E6E6E` | `#848484` |

`test/core/theme/kanso_contrast_test.dart` fails if any text ink drops below
4.5 : 1. Placeholders and disabled states may still look lighter via opacity.

## 7. Shared Components (code: `lib/core/ui/`)

Built once, used by every feature, so each screen stops re-creating its own.

| Component | Replaces | Rules |
| :--- | :--- | :--- |
| `KansoCard` | Ad-hoc `Container` + border + radius | `lg` radius, hairline border, `md` padding, optional `onTap` with ripple |
| `KansoIconButton` | `_TopCircleButton` and bare `IconButton`s | 48dp target, required `tooltip` (also the TalkBack label) |
| `showKansoSheet()` | Each feature's `showModalBottomSheet` | `isScrollControlled`, 85% max height, drag handle, `xl` top radius, scrollable body, keyboard inset |
| `KansoSectionHeader` | `_SectionLabel`, `_SectionHeaderSliver` | `labelLarge`, optional trailing action |
| `KansoEmptyState` | `_EmptyHabitsState`, `_EmptyIdeasState`, … | Icon, one-line title, one-line hint, one primary action |
| `KansoChip` / `KansoPill` | `_ActiveFilterChip`, `_CountPill`, … | `sm` radius / `pill`, `labelMedium`, 48dp tap area when tappable |
| `KansoSegmented` | `_BrightnessSegment`, layout toggles | Wraps M3 `SegmentedButton` with Kanso styling |
| `KansoProgressRing` | 3 separate ring/gauge painters | One painter, `Semantics(value: '…%')` built in |

## 8. Screen-by-Screen Redesign

### 8.1 Navigation shell — **Decided 2026-12-15: Habits becomes Today**
- Keep the floating pill dock (phones) and `NavigationRail` (≥ 720dp), max 4
  destinations + the `+` quick capture.
- **Open question:** rename the *Habits* tab to **Today** and make it the
  home screen for "what do I do today" (habits for today + a one-line journal
  prompt). Alternative: keep the tabs as they are.

### 8.2 Today / Habits
- Above the fold: date + week strip, then **today's habits list**. Nothing else.
- Move *Today's Read* and the category rings into one collapsible "Summary" card
  below the list (closed by default, remembers its state).
- Filter & sort stays in the top bar; active filters show as one dismissible row.
- Habit card: name, today's value, one primary action (✓ or `+`). Long-press or
  tap opens detail. No more than 2 lines of text per card.

### 8.3 Habit detail
- Replace the long single scroll with three tabs: **Overview** (streaks, heatmap),
  **Calendar** (monthly backfill), **Notes**.
- Edit, archive and delete move into an overflow menu (`⋮`) in the app bar.

### 8.4 Ideas
- Search bar pinned at the top while scrolling; tag chips scroll horizontally.
- Grid card shows title + 3 lines max; full text in the detail sheet.
- Long-press actions (pin, color, delete) also reachable from the detail sheet,
  because long-press is hard to discover.

### 8.5 Journal
- Editor first: mood row and text field at the top; **Day Snapshot** becomes a
  collapsible card underneath.
- Mood options show a word label (e.g. "Good") under each color, so mood is never
  shown by color alone.
- Templates and history live in the app bar (`⋮` and a calendar icon).

### 8.6 Analytics
- Order: score dial → 3 KPI tiles → one insight sentence → charts → per-habit list.
- Every chart has a one-line text summary above it (for TalkBack and quick reading).
- Period switcher (Month / Custom) is one `KansoSegmented` control.

### 8.7 Settings
- Split the single long page into a short main list that opens sub-pages:
  **Appearance** (style, brightness, font, app icon), **Data & backup**,
  **Archived habits**, **About & privacy**.

## 9. Accessibility & Quality Checklist (run before every UI merge)

- [ ] Works in all 6 theme combinations (2 styles × Light/Dark/Auto).
- [ ] No `Color(0x…)`, `fontSize:`, or raw spacing numbers in `lib/features/`.
- [ ] Every icon-only control has a `tooltip` / semantic label; custom painters
      (heatmap, rings, dial, charts) expose a `Semantics` label with their value.
- [ ] Every tap target ≥ 48×48dp, with ≥ 8dp between targets.
- [ ] Readable text ≥ 4.5 : 1 contrast; icons and borders that carry meaning ≥ 3 : 1.
- [ ] Nothing communicated by color alone (mood, heatmap, status).
- [ ] No overflow at 200% text scale and in an 800×600 landscape window.
- [ ] Respects safe areas; list content is not hidden behind the floating dock.
- [ ] Animations use `KansoMotion` and turn off when the system asks.
- [ ] Every list/screen has an empty state and a loading state.
- [ ] Tested once with TalkBack on a real device (focus order matches visual order).


---

# Part III — Kanso Ink (v1.4.0)

Kanso means simplicity: remove what is not needed. Kanso Ink takes its feel from
brush painting, hand stamps and printed train tickets, but every word in the app
stays plain English. **No Japanese words or characters anywhere in the UI.**

## 10. Ink palette & seal
- **Paper** (light) and **Ink night** (dark) are one theme style, `KansoThemeStyle.ink`
  (`KansoPalette.inkLight` / `inkDark`, `palette.isInk`).
- One loud colour only: the **seal red** (`palette.seal`, `#C23B22`, `#E0553A` on dark)
  for done stamps, the `+` dock button and the heading swash. In other themes `seal`
  falls back to `primary`.
- **Natural dyes** (`KansoDyes`, `lib/core/theme/kanso_dyes.dart`): Indigo, Tea green,
  Persimmon, Gold, Plum, Blossom pink, Celadon, Vermilion, Night blue. Offered first in
  the habit builder, before the 18 pastels. Always pass through `resolveAccent`.
- **Paper grain** (`KansoPaperGrain`, `assets/textures/paper_grain.png`) lies over the
  tab screens in Kanso Ink only; it ignores touches and screen readers.

## 11. Type
- Large headings (`displaySmall`, `headlineMedium`, `titleLarge`) use **Shippori Mincho**
  (OFL, subset to English letters, weights 600/800) in Kanso Ink only. Reading text keeps
  the user's chosen font. Small dates and counters use JetBrains Mono.

## 12. Ink components (`lib/core/ui/`)
| Component | Use |
| :--- | :--- |
| `KansoBrushCircle` | Day meter on Today, the log sheet dial |
| `KansoSealStamp` | Red seal with a brush check = done. Lands with the stamp motion |
| `KansoBrushSwash` | Short brush stroke under the Today heading |
| `KansoPaperGrain` | Paper fibres overlay (Ink only) |

## 13. Today (v1.4.0)
- Header: date (mono), "Today" with a red swash, a **Micro-season** nature line from the
  72 five-day seasons (English), and the brush-circle day meter ("2/6 stamped").
- **Seed of the day:** one of the five least recently touched ideas, rotating daily.
- Habits grouped by **time of day** (Morning until 11:00, Day, Night after 19:00, Anytime).
  The current part and Anytime are open; others fold. Tap a header to fold/open.
- Card: dye edge and tint, name, progress line, `+1`/`+10` step button for numbers,
  stamp square. Tap square = stamp; tap card = detail; hold = log sheet or note;
  swipe left = **rest day** (keeps the streak, 2 a month by default).
- All done: a small bell (once a day) and "Beautifully done. Every habit stamped."

## 14. Sound & feel
- Four sounds, bundled `.ogg` (under 12 KB each), played at low volume by Android
  SoundPool through the `com.rasesh.kanso/feel` channel: **Tap** (steps, buttons),
  **Stamp** (done), **Paper** (sheets, folding), **Bell** (all done, once a day).
- Each sound has a vibration partner. When the phone is on **silent or vibrate**, Kanso
  vibrates instead of playing sound. Settings → Sound & feel has both switches and a
  button to hear each sound.
- Motions: seal stamp (scale 1.7→1 with a small turn, 380 ms), brush circle fill
  (800 ms). Both are off when Android's Remove animations is on (`KansoMotion.of`).

## 15. Ideas platform (v1.6.0)
- Every idea is a **ticket**: `No. 0028` and time in mono, serif title, first
  line, `FROM <where your head was> → TO <outcome, next step or ?>`, and three
  punch holes (one filled per stage). Paper tint and left edge use the stage dye:
  Seed = tea green, Sprout = indigo, Bloom = blossom pink, Let go = faded.
- Tabs: Waiting · Growing · Bloomed · All (All hides let-go tickets), with counts.
  A seed left 5+ days shows "waiting N days" in seal red.
- **Dump it here** sheet: title (required), optional line, "Where was your
  head?" chips (Walk, Work, Commute, Shower, Bed), then the printed ticket and
  "On the platform. Go back to your day." Paper sound, then Stamp.
- **Thinking time** (`/ideas/think`): one ticket at a time, Seed → Sprout →
  Bloom rail with "Punch forward" (Stamp sound), three questions, Connects to,
  then Make it a ritual (seal red), Journal it, Let go (with Undo).

## 16. Journal and insights (v1.7.0)
- **Inner weather** replaces moods (same 1–5 score): Stormy = night blue,
  Rainy = indigo, Cloudy = stone `#6E6A5E`, Sunny = persimmon, Rainbow = gold.
  Label: "What was the weather inside you?".
- **Day ticket** under the date: `TODAY'S TICKET · 15 DEC` in mono, then
  "4 / 6 rituals stamped · 1 idea dumped"; left edge and tint in the day's
  weather dye (seal red when none), weather icon and a Stamp book button.
- **Stamp book** (`/journal/stamps`): Monday-first month grid, weather icon per
  written day, faint dot for empty days, faded future days. Stats: stamps,
  "mostly <weather>", longest run in a row. Tapping a day shows
  `TUE 8 DEC · RAINY`, a snippet and "Open this day".
- **Analytics**: Kanso score card first (score in seal red, Ink serif; 70%
  completion + 30% weather; change since the previous window), then the
  existing hero card, "What your days say" sentences with dye dots, "Your ideas
  this month" stage pills, and weekday bars with one dye per day in Ink.

## 17. Quick capture (v1.8.0)
- **Share target:** shared text opens Dump it here; a short single line fills
  the title, longer text keeps its first line as the title and all of it as
  the note.
- **Shortcuts:** Dump an idea (green ticket), Journal (indigo book), Stamp book
  (red seal), on a paper-coloured circle.
- **Home widget "Kanso today"** (3×2, resizable): paper card `#F2EDE3`, mono
  `TODAY` label, "4 / 6 rituals stamped" in ink, "Seed of the day: …", and a
  seal-red "+ Dump an idea" pill. Tapping the card opens Today.
