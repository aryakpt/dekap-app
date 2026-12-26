import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/profile/domain/usecases/end_with_loss.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class EndPhasePage extends ConsumerStatefulWidget {
  const EndPhasePage({super.key});

  @override
  ConsumerState<EndPhasePage> createState() => _EndPhasePageState();
}

class _EndPhasePageState extends ConsumerState<EndPhasePage> {
  final _note = TextEditingController();
  late final PhaseData? _origin = ref.read(savedProfileProvider)?.data;
  DateTime? _date;
  bool _saving = false;
  bool _dirty = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final origin = _origin;
    final (title, started, babies) = switch (origin) {
      PregnancyData(:final earliestStart) => (
          'Kehamilan berakhir',
          earliestStart,
          1
        ),
      BabyData(:final birthDate, :final babyCount) => (
          'Kami kehilangan bayi kami',
          birthDate,
          babyCount
        ),
      _ => ('', null, 1),
    };
    if (started == null) return const Scaffold();
    return UnsavedGuard(
      dirty: _dirty && !_saving,
      child: OnboardingScaffold(
        title: title,
        description: 'Kami turut berduka. Setelah ini, info kehamilan dan bayi '
            'tidak tampil lagi di Beranda. Semua catatanmu tetap tersimpan di '
            'Kenangan, di halaman Profil.',
        primaryLabel: 'Simpan ke Kenangan',
        onPrimary: _saving ? null : _submit,
        children: [
          if (babies > 1) ...[
            Text(
                'Ini menutup catatan semua bayi. Dekap belum bisa menutup '
                'catatan satu bayi saja.',
                style: DekapType.body
                    .copyWith(color: context.dekapColors.foreground)),
            const SizedBox(height: DekapSpace.s5),
          ],
          DateField(
            key: const Key('loss-date'),
            label: 'Tanggal (boleh dikosongkan)',
            firstDate: started,
            lastDate: ref.watch(todayProvider),
            onChanged: (value) => setState(() {
              _date = value;
              _dirty = true;
            }),
          ),
          const SizedBox(height: DekapSpace.s5),
          TextField(
            key: const Key('loss-note'),
            controller: _note,
            minLines: 3,
            maxLines: 8,
            maxLength: EndWithLoss.maxNoteLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
                labelText: 'Catatan pribadi (boleh dikosongkan)'),
            onChanged: (_) {
              if (!_dirty) setState(() => _dirty = true);
            },
          ),
          const SizedBox(height: DekapSpace.s3),
          Text(
              'Kalau salah tekan, kamu bisa membatalkannya di Profil dalam '
              '${PhaseUndo.days} hari.',
              style: DekapType.bodySm
                  .copyWith(color: context.dekapColors.foregroundMuted)),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final saved = await trySave(
        context,
        () => ref
            .read(profileActionsProvider)
            .endWithLoss(date: _date, note: _note.text));
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.go(Routes.home);
  }
}
