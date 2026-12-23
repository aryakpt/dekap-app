import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';

class PhasePage extends ConsumerWidget {
  const PhasePage({super.key});

  static const _options = [
    (
      Phase.promil,
      Icons.favorite_border,
      'Mencatat haid, masa subur, dan asam folat'
    ),
    (
      Phase.hamil,
      Icons.pregnant_woman_outlined,
      'Memantau usia kehamilan dan HPL'
    ),
    (
      Phase.melahirkan,
      Icons.child_care_outlined,
      'Termasuk bayi prematur, kembar, atau adopsi'
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingDraftProvider.select((d) => d.phase));
    return OnboardingScaffold(
      progress: 0.5,
      title: 'Saat ini Ibu sedang…',
      description:
          'Fase bisa berubah kapan saja; catatan sebelumnya tetap tersimpan.',
      primaryLabel: 'Lanjut',
      onPrimary: selected == null ? null : () => context.push(Routes.phaseData),
      children: [
        for (final (phase, icon, desc) in _options) ...[
          _PhaseOption(
            phase: phase,
            icon: icon,
            description: desc,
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
  const _PhaseOption({
    required this.phase,
    required this.icon,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  final Phase phase;
  final IconData icon;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    const radius = BorderRadius.all(Radius.circular(DekapRadius.card));
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? c.primarySubtle : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? c.primary : c.border,
            width: selected ? DekapBorderWidth.thick : DekapBorderWidth.thin,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DekapSpace.insetMd),
            child: Row(
              children: [
                Icon(icon,
                    size: DekapSize.iconMd,
                    color: selected ? c.onPrimarySubtle : c.primary),
                const SizedBox(width: DekapSpace.s4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(phase.label,
                          style: DekapType.title.copyWith(color: c.foreground)),
                      const SizedBox(height: DekapSpace.s1),
                      Text(description,
                          style: DekapType.bodySm
                              .copyWith(color: c.foregroundMuted)),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? c.primary : c.borderStrong,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
