import 'package:dekap/design_system/components/dekap_art.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_component_tokens.dart';
import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class DekapBanner extends StatelessWidget {
  const DekapBanner({super.key, required this.tint, required this.child});

  final DekapTint tint;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: const BorderRadius.all(
            Radius.circular(DekapComponentSize.cardRadius)),
        child: ColoredBox(
          color: tint.background,
          child: Padding(
            padding: const EdgeInsets.all(DekapComponentSize.cardPadding),
            child: child,
          ),
        ),
      );
}

/// Gambar dengan lingkaran pucat di belakangnya, dipotong oleh tepi banner.
class BannerArt extends StatelessWidget {
  const BannerArt(this.art, {super.key, required this.size});

  final DekapArt art;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _HaloPainter(context.dekapColors.surface
            .withValues(alpha: DekapOpacity.bannerHalo)),
        child: ArtImage(art, size: size),
      );
}

class _HaloPainter extends CustomPainter {
  const _HaloPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2 + DekapSpace.s8,
      Paint()..color = color);

  @override
  bool shouldRepaint(_HaloPainter old) => old.color != color;
}
