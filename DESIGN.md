# Kanso — Design System (`DESIGN.md`)

> Crafted for **Kanso** (`com.rasesh.kanso`) — an offline-first Android 17 (API 37) habit tracker, idea board, daily journal, and self-analytics app.
> Visual direction fuses **HabitKit's** airy tactile habit tracking with **stoic.'s** calm monochrome editorial restraint, while preserving Kanso's original identity.

## 1. Design Principles (Operate & Read Modes)

- **Calm clarity over decoration:** Generous whitespace, crisp 1px borders, subtle surface contrast, zero muddy gradients.
- **One-thumb Android ergonomics:** Primary actions sit in natural thumb zones; circular top-bar utilities (Settings, Filter, View, Add) maintain 44–48dp hit targets.
- **True dual-world theming:** Every component consumes semantic tokens from `context.kanso` (`KansoPalette` `ThemeExtension`) — zero hardcoded light/dark colors.
- **Strict monochrome fidelity:** When **Stoic Monochrome** is active, every habit accent, heatmap ramp, progress ring, mood pill, and chart bar deterministically maps to pure black/white luminance steps with zero chromatic leakage.

## 2. Two Theme Styles × Three Brightness Modes

Users choose **Theme Style** (`Kanso Pastel` or `Stoic Monochrome`) independently from **Appearance Mode** (`System Auto`, `Light`, or `Dark`).

| Palette | Canvas | Card Surface | Subtle Surface | Hairline Border | Primary Ink | Secondary Ink | Muted Ink |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Kanso Pastel · Light** | `#F6F6F4` | `#FFFFFF` | `#EFEFEA` | `#E6E6E0` | `#121316` | `#636872` | `#9CA1AA` |
| **Kanso Pastel · Dark** | `#0D0E11` | `#15171C` | `#1D2027` | `#282C35` | `#F2EFE9` | `#9A9FA8` | `#5E6470` |
| **Stoic Monochrome · Light** | `#F5F5F5` | `#FFFFFF` | `#EBEBEB` | `#DFDFDF` | `#000000` | `#595959` | `#8E8E8E` |
| **Stoic Monochrome · Dark** | `#000000` | `#0E0E0E` | `#1A1A1A` | `#2A2A2A` | `#FFFFFF` | `#A3A3A3` | `#6E6E6E` |

### Monochrome Accent & Heatmap Ramp
- In **Stoic Monochrome Light**, completed tiles, active rings, and primary CTAs use pure `#000000` (with `#FFFFFF` foreground) and 4-step ink opacity ramps (`0.14`, `0.36`, `0.64`, `1.0`).
- In **Stoic Monochrome Dark**, everything inverts cleanly to pure `#FFFFFF` (with `#000000` foreground) and 4-step white luminance ramps (`0.16`, `0.38`, `0.68`, `1.0`).

## 3. Five Curated Font Styles (`KansoFontStyle`)

All 5 options are open-source Google Fonts (OFL) with automatic local device caching and safe system fallback:

1. **Stoic Sans (`Plus Jakarta Sans`)** — Default. Bold geometric humanist sans with tight display tracking (`-0.6`) for calm lowercase editorial headers (`good morning.`, `journal.`, `trends.`).
2. **Clean UI (`DM Sans`)** — Low-contrast geometric sans-serif tuned for compact habit dashboards, heatmaps, and dense calendar figures.
3. **Calm Reader (`Lexend`)** — Wide-aperture, low-visual-stress typeface engineered for relaxed long-form journaling.
4. **Journal Serif (`Lora`)** — Contemporary literary serif giving daily reflections and Stoic quotes a timeless notebook feel.
5. **Studio Grotesk (`Space Grotesk`)** — Architectural geometric grotesk with crisp tabular personality for analytics and idea cards.

## 4. Signature UI Patterns

- **Floating Pill Dock:** Rounded floating bottom navigation pill (`radius: 32`) on phones; adaptive `NavigationRail` on tablets/foldables (`>= 720dp`).
- **HabitKit-Inspired Habit Cards:** Subtle pastel card wash (Light Pastel) or crisp framed card (Dark / Monochrome), rounded-square icon tile, segmented circular `+` progress button for numeric habits, squircle `✓` button for Yes/No habits, and rounded-dot heatmap grid.
- **Interactive Habit Detail:** Month + weekday labeled heatmap, streak & cadence pills, monthly calendar with inline counts, progress underlines, top-right 3-line note indicator, long-press-to-add-note, HabitKit-style numeric log bottom sheet (`-` / value / `+`, progress bar, `+1` / `+5` / Goal / Reset pills, note icon, `Save` CTA), and chronological Notes feed.
- **Stoic Editorial Touches:** Bold lowercase greetings/titles, tracked uppercase micro-labels (`11sp`, `letterSpacing: 1.4`), offline Daily Stoic Wisdom quote card in Journal, and numbered privacy principles (`01.`–`03.`) in Settings.
