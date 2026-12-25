import 'package:dekap/design_system/components/icon_bubble.dart';
import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_decor.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:dekap/design_system/tokens/dekap_typography.dart';
import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.tint,
      required this.title,
      required this.message,
      this.action});

  final IconData icon;
  final DekapTint tint;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DekapSpace.s8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBubble(icon: icon, tint: tint, size: 72, halo: true),
          const SizedBox(height: DekapSpace.stackLg),
          Text(title,
              textAlign: TextAlign.center,
              style: DekapType.h3.copyWith(color: c.foreground)),
          const SizedBox(height: DekapSpace.stackSm),
          Text(message,
              textAlign: TextAlign.center,
              style: DekapType.body.copyWith(color: c.foregroundMuted)),
          if (action != null) ...[
            const SizedBox(height: DekapSpace.stackLg),
            action!,
          ],
        ],
      ),
    );
  }
}
