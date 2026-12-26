import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:material_ui/material_ui.dart';

class PhaseOption extends StatelessWidget {
  const PhaseOption(
      {super.key,
      required this.phase,
      required this.selected,
      required this.onTap});

  final Phase phase;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final style = PhaseStyle.of(context, phase);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: DekapSurfaceCard(
        onTap: onTap,
        elevated: selected,
        color: selected ? c.surface : style.tint.background,
        borderColor: selected ? style.tint.accent : null,
        child: Row(
          children: [
            IconBubble(icon: style.icon, tint: style.tint, size: 48),
            const SizedBox(width: DekapSpace.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(phase.label,
                      style:
                          DekapType.bodyStrong.copyWith(color: c.foreground)),
                  const SizedBox(height: DekapSpace.s1),
                  Text(style.description,
                      style:
                          DekapType.bodySm.copyWith(color: c.foregroundMuted)),
                ],
              ),
            ),
            const SizedBox(width: DekapSpace.s2),
            AnimatedContainer(
              duration: DekapMotion.duration(context, DekapDuration.fast),
              width: DekapSize.iconMd,
              height: DekapSize.iconMd,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? style.tint.accent : Colors.transparent,
                border: Border.all(
                    color: selected ? style.tint.accent : c.borderStrong,
                    width: DekapBorderWidth.thick),
              ),
              child: selected
                  ? Icon(Icons.check_rounded,
                      size: DekapSize.iconXs, color: c.surface)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
