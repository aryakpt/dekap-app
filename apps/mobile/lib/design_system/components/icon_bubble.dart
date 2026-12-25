import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:material_ui/material_ui.dart';

class IconBubble extends StatelessWidget {
  const IconBubble(
      {super.key,
      required this.icon,
      required this.tint,
      this.size = 56,
      this.halo = false});

  final IconData icon;
  final DekapTint tint;
  final double size;
  final bool halo;

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.background,
            Color.lerp(tint.background, tint.accent, 0.25)!
          ],
        ),
      ),
      child: Icon(icon, size: size * 0.46, color: tint.foreground),
    );
    if (!halo) return bubble;
    return Container(
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: tint.background.withValues(alpha: 0.45)),
      child: bubble,
    );
  }
}
