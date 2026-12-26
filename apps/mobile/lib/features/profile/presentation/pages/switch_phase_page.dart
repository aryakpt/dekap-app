import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_data_form.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:dekap/features/onboarding/domain/usecases/suggest_phase_data.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SwitchPhasePage extends ConsumerStatefulWidget {
  const SwitchPhasePage({super.key, required this.target});

  final Phase target;

  @override
  ConsumerState<SwitchPhasePage> createState() => _SwitchPhasePageState();
}

class _SwitchPhasePageState extends ConsumerState<SwitchPhasePage> {
  final _form = GlobalKey<PhaseDataFormState>();
  late final OnboardingProfile? _origin = ref.read(savedProfileProvider);
  bool _saving = false;
  bool _dirty = false;

  @override
  Widget build(BuildContext context) {
    final origin = _origin;
    if (origin == null || origin.phase == widget.target) {
      return OnboardingScaffold(
        title: 'Kamu sudah di fase ini',
        primaryLabel: 'Ke Profil',
        onPrimary: () => context.go(Routes.profile),
        children: const [],
      );
    }
    final style = PhaseStyle.of(context, widget.target);
    return UnsavedGuard(
        dirty: _dirty,
        child: OnboardingScaffold(
          hero: Align(
            alignment: Alignment.centerLeft,
            child: ArtBubble(style.art,
                color: style.tint.background, size: DekapSize.artLg),
          ),
          title: style.formTitle,
          description: style.formDescription,
          primaryLabel: 'Ganti fase',
          onPrimary: _saving ? null : () => _submit(origin),
          children: [
            PhaseDataForm(
              key: _form,
              onChanged: () => setState(() => _dirty = true),
              phase: widget.target,
              suggestion: suggestPhaseData(origin, widget.target,
                  today: ref.watch(todayProvider)),
            ),
          ],
        ));
  }

  Future<void> _submit(OnboardingProfile origin) async {
    final data = await _form.currentState!.submit();
    if (data == null || !mounted) return;
    if (!await _confirm(origin.phase, data) || !mounted) return;
    setState(() => _saving = true);
    final saved = await trySave(
        context, () => ref.read(profileActionsProvider).switchTo(data));
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.go(Routes.home);
  }

  Future<bool> _confirm(Phase from, PhaseData data) async {
    final premature = data is BabyData && data.isPremature;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Pindah ke fase ${data.phase.label}?'),
        content: Text([
          'Beranda akan mengikuti fase baru. Data ${from.label} tetap tersimpan di riwayat.',
          if (premature)
            'Si kecil lahir sebelum 37 minggu, jadi Dekap memakai mode prematur dengan usia koreksi.',
        ].join('\n\n')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ya, pindah')),
        ],
      ),
    );
    return ok ?? false;
  }
}
