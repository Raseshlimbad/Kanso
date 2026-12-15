import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/kanso_tokens.dart';

/// The red "done" seal: a rounded square with a brush-drawn check. When
/// [animate] is true it lands like a hand stamp (scale down and settle).
class KansoSealStamp extends StatelessWidget {
  const KansoSealStamp({
    super.key,
    required this.color,
    this.size = 44,
    this.animate = true,
  });

  final Color color;
  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final seal = SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _SealPainter(color)),
    );
    final duration = KansoMotion.of(context, const Duration(milliseconds: 380));
    if (!animate || duration == Duration.zero) {
      return Transform.rotate(angle: -8 * math.pi / 180, child: seal);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (context, t, child) {
        final scale = 1.7 - 0.7 * t;
        final angle = (-16 + 8 * t) * math.pi / 180;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.rotate(
            angle: angle,
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: seal,
    );
  }
}

class _SealPainter extends CustomPainter {
  _SealPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Rect.fromLTWH(s * 0.06, s * 0.06, s * 0.88, s * 0.88);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.16));

    // Slightly uneven ink: a soft fill plus a heavier outer edge.
    canvas.drawRRect(rrect, Paint()..color = color.withValues(alpha: 0.10));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.075,
    );
    canvas.drawRRect(
      rrect.deflate(s * 0.09),
      Paint()
        ..color = color.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.025,
    );

    final check =
        Path()
          ..moveTo(s * 0.27, s * 0.52)
          ..quadraticBezierTo(s * 0.36, s * 0.60, s * 0.43, s * 0.70)
          ..quadraticBezierTo(s * 0.56, s * 0.44, s * 0.76, s * 0.27);
    canvas.drawPath(
      check,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SealPainter old) => old.color != color;
}
