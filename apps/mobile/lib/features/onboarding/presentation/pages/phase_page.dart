import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_option.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhasePage extends ConsumerWidget {
  const PhasePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(onboardingDraftProvider.select((d) => d.phase));
    return OnboardingScaffold(
      step: 1,
      title: 'Saat ini kamu sedang…',
      description:
          'Fase bisa berubah kapan saja; catatan sebelumnya tetap tersimpan.',
      primaryLabel: 'Lanjut',
      onPrimary: selected == null ? null : () => context.push(Routes.phaseData),
      children: [
        for (final phase in Phase.selectable) ...[
          PhaseOption(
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
