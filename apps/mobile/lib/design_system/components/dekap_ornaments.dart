import 'dart:math' as math;

import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:material_ui/material_ui.dart';

class DekapOrnaments extends StatelessWidget {
  const DekapOrnaments({super.key, required this.decor, this.intensity = 1});

  final DekapDecor decor;
  final double intensity;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
                size: Size.infinite,
                painter: _OrnamentPainter(decor, intensity)),
          ),
        ),
      );
}

class _OrnamentPainter extends CustomPainter {
  const _OrnamentPainter(this.decor, this.intensity);

  final DekapDecor decor;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.clipRect(Offset.zero & size);

    _rings(canvas, Offset(w * 0.98, h * 0.02), w * 0.2, decor.clay.accent);
    _rings(canvas, Offset(-w * 0.02, h * 0.86), w * 0.18, decor.peach.accent);

    _sprig(
        canvas, Offset(-w * 0.03, h * 0.5), w * 0.42, -1.05, decor.sage.accent);
    _sprig(canvas, Offset(w * 1.05, h * 0.6), w * 0.31, math.pi + 0.95,
        decor.clay.accent);

    for (final (x, y, r, color) in [
      (0.07, 0.235, 3.0, decor.peach.accent),
      (0.93, 0.27, 4.0, decor.sage.accent),
      (0.88, 0.31, 2.5, decor.clay.accent),
      (0.12, 0.27, 2.0, decor.clay.accent),
      (0.9, 0.78, 3.5, decor.peach.accent),
      (0.16, 0.72, 2.5, decor.sage.accent),
    ]) {
      canvas.drawCircle(Offset(w * x, h * y), r,
          Paint()..color = color.withValues(alpha: 0.45 * intensity));
    }
  }

  void _rings(Canvas canvas, Offset center, double radius, Color color) {
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(
        center,
        radius * (1 + i * 0.38),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: (0.24 - i * 0.05) * intensity),
      );
    }
  }

  void _sprig(
      Canvas canvas, Offset root, double length, double angle, Color color) {
    canvas.save();
    canvas.translate(root.dx, root.dy);
    canvas.rotate(angle);

    final stem = Path()
      ..quadraticBezierTo(length * 0.5, -length * 0.16, length, 0);
    final leaf = Paint()..color = color.withValues(alpha: 0.17 * intensity);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.32 * intensity),
    );

    final metric = stem.computeMetrics().first;
    const pairs = 5;
    for (var i = 1; i <= pairs; i++) {
      final t = metric.getTangentForOffset(metric.length * i / (pairs + 1))!;
      final direction = math.atan2(t.vector.dy, t.vector.dx);
      final leafLength = length * (0.27 - i * 0.022);
      for (final side in [-1, 1]) {
        _leaf(canvas, t.position, direction + side * 0.85, leafLength, leaf);
      }
    }
    final tip = metric.getTangentForOffset(metric.length)!;
    _leaf(canvas, tip.position, math.atan2(tip.vector.dy, tip.vector.dx),
        length * 0.16, leaf);
    canvas.restore();
  }

  void _leaf(
      Canvas canvas, Offset base, double angle, double length, Paint paint) {
    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(angle);
    canvas.drawPath(
      Path()
        ..quadraticBezierTo(length * 0.45, -length * 0.34, length, 0)
        ..quadraticBezierTo(length * 0.45, length * 0.34, 0, 0),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OrnamentPainter old) =>
      old.decor != decor || old.intensity != intensity;
}
