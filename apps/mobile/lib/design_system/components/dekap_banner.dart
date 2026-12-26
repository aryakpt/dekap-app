import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:material_ui/material_ui.dart';

/// Kartu pastel dengan dua bentuk bulat di sudutnya.
class DekapBanner extends StatelessWidget {
  const DekapBanner({super.key, required this.tint, required this.child});

  final DekapTint tint;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = context.dekapDecor;
    final shapes = [d.coral, d.butter, d.sky, d.lilac]
        .where((t) => t.background != tint.background)
        .take(2)
        .map((t) => t.background)
        .toList();
    return ClipRRect(
      borderRadius: const BorderRadius.all(
          Radius.circular(DekapComponentSize.cardRadius)),
      child: CustomPaint(
        painter: _ShapesPainter(tint.background, shapes),
        child: Padding(
          padding: const EdgeInsets.all(DekapComponentSize.cardPadding),
          child: child,
        ),
      ),
    );
  }
}

class _ShapesPainter extends CustomPainter {
  const _ShapesPainter(this.background, this.shapes);

  final Color background;
  final List<Color> shapes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = background)
      ..drawCircle(Offset(size.width * 0.04, -size.height * 0.02), 56,
          Paint()..color = shapes[0])
      ..drawCircle(Offset(size.width - 62, size.height * 0.56), 88,
          Paint()..color = shapes[1]);
  }

  @override
  bool shouldRepaint(_ShapesPainter old) =>
      old.background != background ||
      old.shapes[0] != shapes[0] ||
      old.shapes[1] != shapes[1];
}
