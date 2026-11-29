# Kanso — Design System (`DESIGN.md`)

> Crafted for **Kanso** (`com.rasesh.kanso`) — an offline-first Android 17 (API 37) habit tracker, quick idea board, daily journal, and self-analytics app.
> Visual direction pairs airy tactile habit tracking with calm monochrome editorial restraint and precision instrumentation.

## 1. Design Principles

- **Calm clarity over decoration:** Generous whitespace, crisp 1px borders, subtle surface contrast, zero muddy gradients.
- **One-thumb Android ergonomics:** Primary actions sit in natural thumb zones; circular top-bar utilities (Settings, Filter, View, Add) maintain 44–48dp hit targets.
- **True dual-world theming:** Every component consumes semantic tokens from `context.kanso` (`KansoPalette` `ThemeExtension`) — zero hardcoded light/dark colors.
- **Strict monochrome fidelity:** When **Pure Monochrome** is active, every habit accent, heatmap ramp, progress ring, mood pill, and chart bar deterministically maps to pure black/white luminance steps with zero chromatic leakage.

## 2. Two Theme Styles × Three Brightness Modes

Users choose **Theme Style** (`Kanso Pastel` or `Pure Monochrome`) independently from **Appearance Mode** (`Auto (Device)`, `Light`, or `Dark`).

| Palette | Canvas | Card Surface | Subtle Surface | Hairline Border | Primary Ink | Secondary Ink | Muted Ink |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Kanso Pastel · Light** | `#F6F6F4` | `#FFFFFF` | `#EFEFEA` | `#E6E6E0` | `#121316` | `#636872` | `#9CA1AA` |
| **Kanso Pastel · Dark** | `#0D0E11` | `#15171C` | `#1D2027` | `#282C35` | `#F2EFE9` | `#9A9FA8` | `#5E6470` |
| **Pure Monochrome · Light** | `#F5F5F5` | `#FFFFFF` | `#EBEBEB` | `#DFDFDF` | `#000000` | `#595959` | `#8E8E8E` |
| **Pure Monochrome · Dark** | `#000000` | `#0E0E0E` | `#1A1A1A` | `#2A2A2A` | `#FFFFFF` | `#A3A3A3` | `#6E6E6E` |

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
