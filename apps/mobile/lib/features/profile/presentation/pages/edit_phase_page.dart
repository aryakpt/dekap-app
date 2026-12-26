import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_data_form.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class EditPhasePage extends ConsumerStatefulWidget {
  const EditPhasePage({super.key});

  @override
  ConsumerState<EditPhasePage> createState() => _EditPhasePageState();
}

class _EditPhasePageState extends ConsumerState<EditPhasePage> {
  final _form = GlobalKey<PhaseDataFormState>();
  bool _saving = false;
  bool _dirty = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(savedProfileProvider);
    if (profile == null) return const Scaffold();
    final style = PhaseStyle.of(context, profile.phase);
    return UnsavedGuard(
        dirty: _dirty,
        child: OnboardingScaffold(
          hero: Align(
            alignment: Alignment.centerLeft,
            child: ArtBubble(style.art,
                color: style.tint.background, size: DekapSize.artLg),
          ),
          title: 'Ubah data',
          description: style.formDescription,
          primaryLabel: 'Simpan',
          onPrimary: _saving ? null : _submit,
          children: [
            PhaseDataForm(
              key: _form,
              onChanged: () => setState(() => _dirty = true),
              phase: profile.phase,
              initial: profile.data,
              lastPeriodFromLog: ref.watch(loggedPeriodsProvider).isNotEmpty,
            ),
          ],
        ));
  }

  Future<void> _submit() async {
    final data = await _form.currentState!.submit();
    if (data == null || !mounted) return;
    setState(() => _saving = true);
    final saved = await trySave(
        context, () => ref.read(profileActionsProvider).updateData(data));
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Perubahan disimpan')));
    context.pop();
  }
}
