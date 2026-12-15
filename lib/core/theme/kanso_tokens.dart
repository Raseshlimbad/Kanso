import 'package:flutter/widgets.dart';

// Kanso design tokens: the named sizes every screen should use instead of
// typing raw numbers. Values match `DESIGN.md` §6. Colors live in
// `KansoPalette` (`context.kanso`) and text styles in `Theme.of(context)
// .textTheme`; these classes cover everything else.

/// Spacing scale: 4dp base on an 8dp rhythm (`DESIGN.md` §6.1).
abstract final class KansoSpace {
  /// 4dp. Icon-to-label gap, chip internals.
  static const double xxs = 4;

  /// 8dp. Between related items in a row or column.
  static const double xs = 8;

  /// 12dp. Card inner gaps, list item vertical padding.
  static const double sm = 12;

  /// 16dp. Screen side gutter on phones, card padding.
  static const double md = 16;

  /// 24dp. Between sections; side gutter on windows 600dp and wider.
  static const double lg = 24;

  /// 32dp. Between major screen regions.
  static const double xl = 32;

  /// 48dp. Empty-state and hero spacing.
  static const double xxl = 48;

  /// Side gutter for the current window width: [md] on phones, [lg] from
  /// 600dp up.
  static double gutter(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= 600 ? lg : md;
  }
}

/// Corner radius scale (`DESIGN.md` §6.2).
abstract final class KansoRadius {
  /// 8dp. Chips, heatmap tiles, small inputs.
  static const double sm = 8;

  /// 12dp. Buttons, text fields, list tiles.
  static const double md = 12;

  /// 16dp. Cards.
  static const double lg = 16;

  /// 24dp. Bottom sheet top corners, dialogs.
  static const double xl = 24;

  /// Fully rounded ends for pills, the nav dock and segmented controls.
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));

  /// Rounded top corners only, for bottom sheets.
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}

/// Icon sizes (`DESIGN.md` §6.4).
abstract final class KansoIconSize {
  /// 16dp. Inline with text.
  static const double sm = 16;

  /// 20dp. Inside chips and buttons.
  static const double md = 20;

  /// 24dp. Standalone icons and navigation.
  static const double lg = 24;

  /// 48dp. Minimum tap area around any tappable icon (Android guideline).
  static const double minTapTarget = 48;
}

/// Animation durations and curves (`DESIGN.md` §6.5).
abstract final class KansoMotion {
  /// 150ms. Press feedback, check toggles.
  static const Duration fast = Duration(milliseconds: 150);

  /// 250ms. Expand/collapse, tab content swap.
  static const Duration medium = Duration(milliseconds: 250);

  /// 400ms. Sheet entrance, progress ring fill.
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve fastCurve = Curves.easeOut;
  static const Curve mediumCurve = Curves.easeInOutCubic;
  static const Curve slowCurve = Curves.easeOutCubic;

  /// Returns [duration], or [Duration.zero] when the user has asked the
  /// system to turn animations off.
  static Duration of(BuildContext context, Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
  }
}
