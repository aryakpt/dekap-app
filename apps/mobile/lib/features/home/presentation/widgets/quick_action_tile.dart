import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class QuickActionTile extends StatelessWidget {
  const QuickActionTile(
      {super.key,
      required this.tint,
      required this.icon,
      required this.label,
      required this.detail,
      required this.onTap,
      this.attention = false});

  final DekapTint tint;
  final IconData icon;
  final String label;
  final String detail;
  final VoidCallback onTap;
  final bool attention;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Semantics(
      button: true,
      label: 'Catat $label, ${attention ? 'perlu perhatian' : detail}',
      excludeSemantics: true,
      onTap: onTap,
      child: DekapSurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.all(DekapSpace.s4),
        child: Row(
          children: [
            IconBubble(icon: icon, tint: tint, size: 40),
            const SizedBox(width: DekapSpace.s3),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: DekapType.label.copyWith(color: c.foreground)),
                  Text(attention ? 'Perlu perhatian' : detail,
                      style: DekapType.caption.copyWith(
                          color: attention ? c.error : c.foregroundSubtle)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
