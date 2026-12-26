import 'package:dekap/app/routes.dart';
import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/suggest_phase_data.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/gestational_age_fields.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class QuickBirthPage extends ConsumerStatefulWidget {
  const QuickBirthPage({super.key});

  @override
  ConsumerState<QuickBirthPage> createState() => _QuickBirthPageState();
}

class _QuickBirthPageState extends ConsumerState<QuickBirthPage> {
  final _form = GlobalKey<FormState>();
  final _weeks = TextEditingController();
  final _days = TextEditingController();
  late final PregnancyData? _pregnancy =
      ref.read(savedProfileProvider)?.pregnancy;
  late DateTime _date = ref.read(todayProvider);
  int _babyCount = 1;
  bool _editingAge = false;
  bool _saving = false;
  bool _dirty = false;

  @override
  void dispose() {
    _weeks.dispose();
    _days.dispose();
    super.dispose();
  }

  WeeksDays? get _computed => gestationalAgeAtBirth(_pregnancy!.lmp, _date);

  void _change(VoidCallback change) => setState(() {
        change();
        _dirty = true;
      });

  void _editAge() {
    final age = _computed;
    _change(() {
      _editingAge = true;
      _weeks.text = age == null ? '' : '${age.weeks}';
      _days.text = age == null ? '' : '${age.days}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final today = ref.watch(todayProvider);
    if (_pregnancy == null) return const Scaffold();
    final muted = DekapType.bodySm.copyWith(color: c.foregroundMuted);
    final computed = _computed;
    return UnsavedGuard(
      dirty: _dirty,
      child: OnboardingScaffold(
        hero: Align(
          alignment: Alignment.centerLeft,
          child: ArtBubble(DekapArt.baby,
              color: context.dekapDecor.sky.background, size: DekapSize.artLg),
        ),
        title: 'Bayi sudah lahir',
        description: 'Isi yang perlu saja dulu. Nama, berat, dan ukuran lahir '
            'bisa dilengkapi nanti di Profil.',
        primaryLabel: 'Simpan',
        onPrimary: _saving ? null : _submit,
        children: [
          DekapSurfaceCard(
            padding: const EdgeInsets.all(DekapSpace.s5),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DateField(
                    key: const Key('date-field'),
                    label: 'Tanggal lahir',
                    firstDate: _pregnancy.earliestStart,
                    lastDate: today,
                    initialValue: _date,
                    validator: (d) => validatePastDate(d, today: today),
                    onChanged: (d) => _change(() => _date = d),
                  ),
                  const SizedBox(height: DekapSpace.s5),
                  Text('Jumlah bayi',
                      style: DekapType.label.copyWith(color: c.inputLabel)),
                  const SizedBox(height: DekapSpace.s2),
                  DekapSegmented<int>(
                    options: const {1: 'Tunggal', 2: 'Kembar 2', 3: 'Kembar 3'},
                    value: _babyCount,
                    onChanged: (v) => _change(() => _babyCount = v),
                  ),
                  const SizedBox(height: DekapSpace.s5),
                  if (_editingAge || computed == null) ...[
                    if (computed == null) ...[
                      Text(
                          'Usia kehamilan di tanggal ini tidak bisa dihitung '
                          'dari perkiraan lahir. Periksa tanggalnya, atau isi '
                          'usia kehamilan dari dokter atau bidan.',
                          style: muted),
                      const SizedBox(height: DekapSpace.s4),
                    ],
                    GestationalAgeFields(
                        weeks: _weeks,
                        days: _days,
                        onChanged: () => _change(() {})),
                  ] else ...[
                    Text('Usia kehamilan saat lahir',
                        style: DekapType.label.copyWith(color: c.inputLabel)),
                    const SizedBox(height: DekapSpace.s1),
                    Text(computed.label,
                        style:
                            DekapType.bodyStrong.copyWith(color: c.foreground)),
                    Text('Dihitung dari perkiraan lahir.', style: muted),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                          onPressed: _editAge,
                          child: const Text('Ubah usia kehamilan')),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: DekapSpace.s3),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
                onPressed: () => context.push(Routes.endPhase),
                child: const Text('Kehamilan berakhir')),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final computed = _computed;
    final age = _editingAge || computed == null
        ? WeeksDays(int.parse(_weeks.text), int.tryParse(_days.text) ?? 0)
        : computed;
    final data = BabyData.of(
      birthDate: _date,
      gestationalWeeks: age.weeks,
      gestationalDays: age.days,
      babies: [for (var i = 1; i <= _babyCount; i++) Baby(number: i)],
    );
    final ok = await confirmAction(
      context,
      title: 'Simpan data kelahiran?',
      body: [
        'Lahir ${formatTanggal(_date)} di usia kehamilan ${age.label}'
            '${_babyCount > 1 ? ', kembar $_babyCount' : ''}.',
        'Pengingat vitamin kehamilan berhenti dan Beranda berganti ke catatan '
            'bayi. Data kehamilan tetap tersimpan di riwayat.',
        if (data.isPremature)
          'Si kecil lahir sebelum 37 minggu, jadi Dekap memakai mode prematur '
              'dengan usia koreksi.',
        'Bisa dibatalkan di Profil dalam ${PhaseUndo.days} hari.',
      ].join('\n\n'),
      confirm: 'Ya, simpan',
    );
    if (!ok || !mounted) return;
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
}
