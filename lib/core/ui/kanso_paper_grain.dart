import 'package:material_ui/material_ui.dart';

/// Faint paper fibres over the whole app in Kanso Ink. Purely visual:
/// it ignores touches and is hidden from screen readers.
class KansoPaperGrain extends StatelessWidget {
  const KansoPaperGrain({super.key, required this.dark});

  final bool dark;

  static const String assetPath = 'assets/textures/paper_grain.png';

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Opacity(
          opacity: dark ? 0.35 : 0.8,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage(assetPath),
                repeat: ImageRepeat.repeat,
                scale: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
