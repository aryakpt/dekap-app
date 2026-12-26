import 'package:dekap/design_system/components/dekap_ornaments.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:material_ui/material_ui.dart';

class DekapBackdrop extends StatelessWidget {
  const DekapBackdrop(
      {super.key, required this.child, this.intensity = 1, this.calm = false});

  final Widget child;
  final double intensity;

  /// Tanpa ranting dan bulatan samping, untuk layar yang banyak dibaca.
  final bool calm;

  @override
  Widget build(BuildContext context) {
    final d = context.dekapDecor;
    final size = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.55],
                colors: [
                  Color.lerp(d.gradientBottom, d.gradientTop, intensity)!,
                  d.gradientBottom
                ],
              ),
            ),
          ),
        ),
        _Blob(
            color: d.blobs[0],
            diameter: size.width * 0.7,
            top: -size.width * 0.25,
            right: -size.width * 0.2,
            opacity: 0.55 * intensity),
        if (!calm) ...[
          _Blob(
              color: d.blobs[1],
              diameter: size.width * 0.55,
              top: size.height * 0.12,
              left: -size.width * 0.3,
              opacity: 0.6 * intensity),
          _Blob(
              color: d.blobs[2],
              diameter: size.width * 0.5,
              top: size.height * 0.32,
              right: -size.width * 0.28,
              opacity: 0.5 * intensity),
        ],
        Positioned.fill(
            child: DekapOrnaments(decor: d, intensity: intensity, calm: calm)),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob(
      {required this.color,
      required this.diameter,
      required this.opacity,
      this.top,
      this.left,
      this.right});

  final Color color;
  final double diameter;
  final double opacity;
  final double? top;
  final double? left;
  final double? right;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: 0)
            ]),
          ),
        ),
      ),
    );
  }
}
