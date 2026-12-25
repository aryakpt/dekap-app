import 'dart:math' as math;

import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.child,
    this.size = 240,
    this.stroke = 18,
    this.markers = const [],
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final Widget child;
  final double size;
  final double stroke;
  final List<RingMarker> markers;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: progress.clamp(0, 1).toDouble()),
        duration: DekapMotion.duration(context, DekapDuration.slower),
        curve: DekapEasing.standard,
        builder: (_, value, child) => CustomPaint(
          painter: _RingPainter(value, color, trackColor, stroke, markers),
          child: child,
        ),
        child: Center(
            child:
                Padding(padding: EdgeInsets.all(stroke * 1.6), child: child)),
      ),
    );
  }
}

class RingMarker {
  const RingMarker(
      {required this.start, required this.end, required this.color});

  final double start;
  final double end;
  final Color color;
}

class _RingPainter extends CustomPainter {
  _RingPainter(
      this.progress, this.color, this.track, this.stroke, this.markers);

  final double progress;
  final Color color;
  final Color track;
  final double stroke;
  final List<RingMarker> markers;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    const start = -math.pi / 2;
    Paint p(Color c, [double? w]) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w ?? stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(arcRect, 0, math.pi * 2, false, p(track));
    for (final m in markers) {
      canvas.drawArc(arcRect, start + m.start * math.pi * 2,
          (m.end - m.start) * math.pi * 2, false, p(m.color));
    }
    if (progress > 0) {
      const seam = 0.02;
      final sweep = progress * math.pi * 2;
      final from = Color.alphaBlend(
          color.withValues(alpha: 0.55), track.withValues(alpha: 1));
      final shader = SweepGradient(
        colors: [from, color],
        stops: [0, math.min(1, (sweep + seam) / (math.pi * 2))],
        transform: const GradientRotation(start - seam),
      ).createShader(rect);
      canvas.drawCircle(arcRect.topCenter, stroke / 2, Paint()..color = from);
      canvas.drawArc(
          arcRect,
          start,
          sweep,
          false,
          p(color)
            ..strokeCap = StrokeCap.butt
            ..shader = shader);
      final end = Offset(
        arcRect.center.dx + arcRect.width / 2 * math.cos(start + sweep),
        arcRect.center.dy + arcRect.height / 2 * math.sin(start + sweep),
      );
      canvas.drawCircle(end, stroke * 0.62, Paint()..color = track);
      canvas.drawCircle(end, stroke * 0.42, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.track != track ||
      old.markers != markers;
}
