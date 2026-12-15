import 'package:material_ui/material_ui.dart';

import '../theme/kanso_colors.dart';
import '../theme/kanso_tokens.dart';

/// Opens Kanso's standard bottom sheet.
///
/// Follows the `AGENTS.md` sheet rules: scroll-controlled, capped at 85% of
/// the window height, scrollable body, drag handle, and it moves up above the
/// keyboard. [builder] returns only the sheet's content.
Future<T?> showKansoSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.kanso.bgCard,
    shape: const RoundedRectangleBorder(borderRadius: KansoRadius.sheetTop),
    builder:
        (sheetContext) =>
            KansoSheetBody(title: title, child: builder(sheetContext)),
  );
}

/// The layout used inside [showKansoSheet]. Public so tests and custom
/// sheets can reuse it.
class KansoSheetBody extends StatelessWidget {
  const KansoSheetBody({super.key, required this.child, this.title});

  final Widget child;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final palette = context.kanso;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.85;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: KansoSpace.sm),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: palette.borderHairline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            if (title != null) ...[
              const SizedBox(height: KansoSpace.md),
              Semantics(
                header: true,
                child: Text(
                  title!,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  KansoSpace.lg,
                  KansoSpace.md,
                  KansoSpace.lg,
                  KansoSpace.lg,
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
