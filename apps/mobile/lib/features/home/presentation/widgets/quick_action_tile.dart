import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class QuickActionTile extends StatelessWidget {
  const QuickActionTile(
      {super.key,
      required this.tint,
      required this.icon,
      required this.label,
      this.onTap});

  final DekapTint tint;
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: onTap == null ? '$label, segera hadir' : 'Catat $label',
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: DekapType.label.copyWith(color: c.foreground)),
                  Text(onTap == null ? 'Segera hadir' : 'Catat',
                      style: DekapType.caption
                          .copyWith(color: c.foregroundSubtle)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
