import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhasePage extends ConsumerWidget {
  const PhasePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingDraftProvider.select((d) => d.phase));
    return OnboardingScaffold(
      step: 1,
      title: 'Saat ini Ibu sedang…',
      description:
          'Fase bisa berubah kapan saja; catatan sebelumnya tetap tersimpan.',
      primaryLabel: 'Lanjut',
      onPrimary: selected == null ? null : () => context.push(Routes.phaseData),
      children: [
        for (final phase in Phase.values) ...[
          _PhaseOption(
            phase: phase,
            selected: selected == phase,
            onTap: () =>
                ref.read(onboardingDraftProvider.notifier).selectPhase(phase),
          ),
          const SizedBox(height: DekapSpace.s3),
        ],
      ],
    );
  }
}

class _PhaseOption extends StatelessWidget {
  const _PhaseOption(
      {required this.phase, required this.selected, required this.onTap});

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
            IconBubble(icon: style.icon, tint: style.tint, size: 56),
            const SizedBox(width: DekapSpace.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(phase.label,
                      style: DekapType.title.copyWith(color: c.foreground)),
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
