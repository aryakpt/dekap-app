import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class BarMarker {
  const BarMarker({required this.start, required this.end, required this.tint});

  final double start;
  final double end;
  final DekapTint tint;

  @override
  bool operator ==(Object other) =>
      other is BarMarker &&
      other.start == start &&
      other.end == end &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(start, end, tint);
}

class DekapProgressBar extends StatelessWidget {
  const DekapProgressBar(
      {super.key, required this.value, required this.color, this.marker});

  final double value;
  final Color color;
  final BarMarker? marker;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0, 1).toDouble()),
          duration: DekapMotion.duration(context, DekapDuration.slower),
          curve: DekapEasing.standard,
          builder: (context, value, _) => CustomPaint(
            size: const Size(double.infinity, DekapSpace.s3),
            painter:
                _BarPainter(value, color, context.dekapColors.surface, marker),
          ),
        ),
      );
}

class _BarPainter extends CustomPainter {
  const _BarPainter(this.value, this.color, this.track, this.marker);

  final double value;
  final Color color;
  final Color track;
  final BarMarker? marker;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, radius),
        Paint()..color = track);
    void bar(double from, double to, Color color, [double inset = 0]) {
      canvas.drawRRect(
          RRect.fromLTRBR(size.width * from + inset, inset,
              size.width * to - inset, size.height - inset, radius),
          Paint()..color = color);
    }

    if (value > 0) bar(0, value.clamp(size.height / size.width, 1), color);
    if (marker case final m?) {
      bar(m.start, m.end, m.tint.accent);
      bar(m.start, m.end, m.tint.background, DekapBorderWidth.thick);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.value != value ||
      old.color != color ||
      old.track != track ||
      old.marker != marker;
}
