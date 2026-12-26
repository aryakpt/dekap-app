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
  final _closed = <int>{};
  bool _missingChoice = false;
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
    final (title, started) = switch (origin) {
      PregnancyData(:final earliestStart) => (
          'Kehamilan berakhir',
          earliestStart
        ),
      BabyData(:final birthDate) => ('Kami kehilangan bayi kami', birthDate),
      _ => ('', null),
    };
    if (started == null) return const Scaffold();
    final babies = _twins;
    return UnsavedGuard(
      dirty: _dirty && !_saving,
      child: OnboardingScaffold(
        title: title,
        description: 'Kami turut berduka. $_explanation',
        primaryLabel: 'Simpan ke Kenangan',
        onPrimary: _saving ? null : _submit,
        children: [
          if (babies.isNotEmpty) ...[
            Text('Catatan siapa yang dipindahkan ke Kenangan?',
                style: DekapType.label
                    .copyWith(color: context.dekapColors.inputLabel)),
            const SizedBox(height: DekapSpace.s2),
            Wrap(
              spacing: DekapSpace.s2,
              runSpacing: DekapSpace.s2,
              children: [
                for (final baby in babies)
                  FilterChip(
                    label: Text(baby.label),
                    selected: _closed.contains(baby.number),
                    onSelected: (on) => setState(() {
                      on
                          ? _closed.add(baby.number)
                          : _closed.remove(baby.number);
                      _missingChoice = false;
                      _dirty = true;
                    }),
                  ),
              ],
            ),
            if (_missingChoice) ...[
              const SizedBox(height: DekapSpace.s2),
              Semantics(
                liveRegion: true,
                child: Text('Pilih dulu bayinya.',
                    style: DekapType.bodySm
                        .copyWith(color: context.dekapColors.error)),
              ),
            ],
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

  List<Baby> get _twins => switch (_origin) {
        BabyData(:final babies) when babies.length > 1 => babies,
        _ => const [],
      };

  String get _explanation {
    final siblings = _twins.where((b) => !_closed.contains(b.number));
    if (siblings.isEmpty) {
      return 'Setelah ini, info kehamilan dan bayi tidak tampil lagi di '
          'Beranda. Semua catatanmu tetap tersimpan di Kenangan, di halaman '
          'Profil.';
    }
    if (_closed.isEmpty) {
      return 'Catatan bayi yang kamu pilih akan tersimpan di Kenangan, di '
          'halaman Profil.';
    }
    final closed = _twins.where((b) => _closed.contains(b.number));
    return 'Setelah ini, catatan ${babyNames(closed)} tersimpan di Kenangan, '
        'di halaman Profil. Catatan ${babyNames(siblings)} tetap ada di '
        'Beranda.';
  }

  Future<void> _submit() async {
    if (_twins.isNotEmpty && _closed.isEmpty) {
      setState(() => _missingChoice = true);
      return;
    }
    setState(() => _saving = true);
    final saved = await trySave(
        context,
        () => ref.read(profileActionsProvider).endWithLoss(
            date: _date,
            note: _note.text,
            babies: _twins.isEmpty ? null : _closed));
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    context.go(Routes.home);
  }
}
