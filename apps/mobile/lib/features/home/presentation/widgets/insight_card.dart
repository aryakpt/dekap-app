import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class InsightCard extends StatelessWidget {
  const InsightCard(
      {super.key,
      required this.tint,
      required this.icon,
      required this.title,
      required this.body});

  final DekapTint tint;
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: DekapSurfaceCard(
        elevated: false,
        color: tint.background,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(DekapSpace.s2),
              decoration: BoxDecoration(
                color: context.dekapColors.surface.withValues(alpha: 0.7),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: DekapSize.iconSm, color: tint.accent),
            ),
            const SizedBox(height: DekapSpace.s3),
            Text(title,
                style: DekapType.bodyStrong.copyWith(color: tint.foreground)),
            const SizedBox(height: DekapSpace.s1),
            Text(body,
                style: DekapType.bodySm.copyWith(color: tint.foreground)),
          ],
        ),
      ),
    );
  }
}
