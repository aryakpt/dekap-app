import 'package:dekap/design_system/components/dekap_art.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class ArtBubble extends StatelessWidget {
  const ArtBubble(this.art,
      {super.key, this.color, this.size = DekapSize.controlMd});

  final DekapArt art;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color ?? context.dekapColors.surface),
        child: ClipOval(child: ArtImage(art, size: size * 0.7)),
      );
}
