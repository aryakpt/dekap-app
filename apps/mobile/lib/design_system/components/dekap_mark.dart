import 'package:material_ui/material_ui.dart';

/// Lambang Dekap, sama dengan assets/brand/app_icon.svg.
class DekapMark extends StatelessWidget {
  const DekapMark(
      {super.key,
      required this.size,
      required this.parent,
      required this.child});

  final double size;
  final Color parent;
  final Color child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(
            size: Size.square(size), painter: _MarkPainter(parent, child)),
      );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.parent, this.child);

  final Color parent;
  final Color child;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 72)
      ..translate(-18, -18);
    final body = Path()
      ..moveTo(52.17, 38.68)
      ..arcToPoint(const Offset(75.07, 62.18),
          radius: const Radius.circular(21.2), largeArc: true, clockwise: false)
      ..arcToPoint(const Offset(52.17, 38.68),
          radius: const Radius.circular(16.6), largeArc: true)
      ..close();
    final fill = Paint()..color = parent;
    canvas
      ..drawPath(body, fill)
      ..drawPath(
          body,
          Paint()
            ..color = parent
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..strokeJoin = StrokeJoin.round)
      ..drawCircle(const Offset(43.4, 30.6), 7, fill)
      ..drawCircle(const Offset(61, 51.4), 9.4, Paint()..color = child);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.parent != parent || old.child != child;
}
