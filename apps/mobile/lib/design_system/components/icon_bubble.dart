import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:material_ui/material_ui.dart';

class IconBubble extends StatelessWidget {
  const IconBubble(
      {super.key, required this.icon, required this.tint, this.size = 56});

  final IconData icon;
  final DekapTint tint;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration:
            BoxDecoration(shape: BoxShape.circle, color: tint.background),
        child: Icon(icon, size: size * 0.46, color: tint.foreground),
      );
}
