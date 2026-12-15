import 'package:material_ui/material_ui.dart';

/// A short tapered brush stroke drawn under a heading.
class KansoBrushSwash extends StatelessWidget {
  const KansoBrushSwash({
    super.key,
    required this.color,
    this.width = 96,
    this.height = 9,
  });

  final Color color;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, height),
        painter: _SwashPainter(color),
      ),
    );
  }
}

class _SwashPainter extends CustomPainter {
  _SwashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path =
        Path()
          ..moveTo(0, h * 0.55)
          ..quadraticBezierTo(w * 0.05, h * 0.05, w * 0.22, h * 0.2)
          ..quadraticBezierTo(w * 0.6, h * 0.35, w, h * 0.15)
          ..quadraticBezierTo(w * 0.62, h * 0.75, w * 0.2, h * 0.95)
          ..quadraticBezierTo(w * 0.04, h, 0, h * 0.55)
          ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SwashPainter old) => old.color != color;
}
