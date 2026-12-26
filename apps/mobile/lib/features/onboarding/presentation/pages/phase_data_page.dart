import 'package:dekap/app/routes.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_data_form.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PhaseDataPage extends ConsumerStatefulWidget {
  const PhaseDataPage({super.key});

  @override
  ConsumerState<PhaseDataPage> createState() => _PhaseDataPageState();
}

class _PhaseDataPageState extends ConsumerState<PhaseDataPage> {
  final _form = GlobalKey<PhaseDataFormState>();
  bool _saving = false;
  bool _dirty = false;

  /// Disimpan supaya halaman tetap utuh saat draf dikosongkan di akhir.
  Phase? _phase;

  @override
  Widget build(BuildContext context) {
    final phase =
        _phase ??= ref.watch(onboardingDraftProvider.select((d) => d.phase));

    if (phase == null) {
      return OnboardingScaffold(
        step: 1,
        title: 'Pilih fase dulu',
        primaryLabel: 'Kembali',
        onPrimary: () => context.go(Routes.phase),
        children: const [],
      );
    }

    final style = PhaseStyle.of(context, phase);
    return UnsavedGuard(
        dirty: _dirty,
        child: OnboardingScaffold(
          step: 2,
          hero: Align(
            alignment: Alignment.centerLeft,
            child: ArtBubble(style.art,
                color: style.tint.background, size: DekapSize.artLg),
          ),
          title: style.formTitle,
          description: style.formDescription,
          primaryLabel: 'Simpan & lanjut',
          onPrimary: _saving ? null : _submit,
          children: [
            PhaseDataForm(
                key: _form,
                phase: phase,
                onChanged: () => setState(() => _dirty = true))
          ],
        ));
  }

  Future<void> _submit() async {
    final data = await _form.currentState!.submit();
    if (data == null || !mounted) return;
    final draft = ref.read(onboardingDraftProvider.notifier)..setData(data);
    if (data is BabyData && data.isPremature) {
      context.push(Routes.premature);
      return;
    }
    setState(() => _saving = true);
    final saved = await trySave(context, draft.complete);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.go(Routes.home);
  }
}
