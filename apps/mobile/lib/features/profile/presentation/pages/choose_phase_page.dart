import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_option.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ChoosePhasePage extends ConsumerStatefulWidget {
  const ChoosePhasePage({super.key});

  @override
  ConsumerState<ChoosePhasePage> createState() => _ChoosePhasePageState();
}

class _ChoosePhasePageState extends ConsumerState<ChoosePhasePage> {
  Phase? _selected;

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(savedProfileProvider)?.phase;
    final selected = _selected;
    return OnboardingScaffold(
      title: 'Ganti fase',
      description: current == null
          ? null
          : current == Phase.pemulihan
              ? 'Pilih kalau kamu sudah siap. Tidak perlu buru-buru.'
              : 'Sekarang kamu di fase ${current.label}. Data fase ini tetap tersimpan di riwayat.',
      primaryLabel: 'Lanjut',
      onPrimary: selected == null
          ? null
          : () => context.push(Routes.switchPhaseData(selected.name)),
      children: [
        for (final phase in Phase.selectable)
          if (phase != current) ...[
            PhaseOption(
              phase: phase,
              selected: phase == selected,
              onTap: () => setState(() => _selected = phase),
            ),
            const SizedBox(height: DekapSpace.s3),
          ],
        if (current == Phase.hamil || current == Phase.melahirkan)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
                onPressed: () => context.push(Routes.endPhase),
                child: Text(current == Phase.hamil
                    ? 'Kehamilan berakhir'
                    : 'Kami kehilangan bayi kami')),
          ),
      ],
    );
  }
}
