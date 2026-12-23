import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/widgets/phase_style.dart';

class PhaseDataPage extends ConsumerStatefulWidget {
  const PhaseDataPage({super.key});

  @override
  ConsumerState<PhaseDataPage> createState() => _PhaseDataPageState();
}

class _PhaseDataPageState extends ConsumerState<PhaseDataPage> {
  final _formKey = GlobalKey<FormState>();
  final _cycle = TextEditingController(text: '28');
  final _gaWeeks = TextEditingController();
  final _gaDays = TextEditingController();
  final _weight = TextEditingController();
  final _length = TextEditingController();
  final _head = TextEditingController();
  DateTime? _date;
  bool _gaUnknown = false;
  int _babyCount = 1;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_cycle, _gaWeeks, _gaDays, _weight, _length, _head]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phase = ref.watch(onboardingDraftProvider.select((d) => d.phase));
    final today = ref.watch(todayProvider);

    if (phase == null) {
      return OnboardingScaffold(
        step: 1,
        title: 'Pilih fase dulu',
        primaryLabel: 'Kembali',
        onPrimary: () => context.go(Routes.phase),
        children: const [],
      );
    }

    final (title, description, fields) = switch (phase) {
      Phase.promil => (
          'Ceritakan siklusmu',
          'Dipakai untuk memperkirakan masa subur.',
          _promilFields(today)
        ),
      Phase.hamil => (
          'Kapan haid terakhirmu?',
          'Dipakai untuk menghitung usia kehamilan dan HPL.',
          _pregnancyFields(today)
        ),
      Phase.melahirkan => (
          'Kenalkan si kecil',
          'Sesuai catatan saat lahir, misalnya di buku KIA.',
          _babyFields(today)
        ),
    };

    final style = PhaseStyle.of(context, phase);
    return OnboardingScaffold(
      step: 2,
      hero: Align(
        alignment: Alignment.centerLeft,
        child: IconBubble(
            icon: style.icon, tint: style.tint, size: 72, halo: true),
      ),
      title: title,
      description: description,
      primaryLabel: 'Simpan & lanjut',
      onPrimary: _saving ? null : () => _submit(phase, today),
      children: [
        DekapSurfaceCard(
          padding: const EdgeInsets.all(DekapSpace.s5),
          child: Form(key: _formKey, child: Column(children: fields)),
        ),
      ],
    );
  }

  List<Widget> _promilFields(DateTime today) => [
        DateField(
          key: const Key('date-field'),
          label: 'Hari pertama haid terakhir',
          firstDate: today.subtract(const Duration(days: 365)),
          lastDate: today,
          initialValue: _date,
          validator: (d) => validatePastDate(d, today: today),
          onChanged: (d) => _date = d,
        ),
        const SizedBox(height: DekapSpace.s4),
        TextFormField(
          controller: _cycle,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            labelText: 'Rata-rata panjang siklus',
            suffixText: 'hari',
            helperText:
                'Tidak tahu? Biarkan 28 hari; perkiraan membaik setelah 3 siklus tercatat.',
          ),
          validator: validateCycleLength,
        ),
      ];

  List<Widget> _pregnancyFields(DateTime today) => [
        DateField(
          key: const Key('date-field'),
          label: 'Hari pertama haid terakhir (HPHT)',
          helper:
              'Lupa tanggal pastinya? Isi perkiraan; nanti bisa dikoreksi dengan data USG.',
          firstDate: today.subtract(const Duration(days: maxLmpWeeksAgo * 7)),
          lastDate: today,
          initialPickerDate: today.subtract(const Duration(days: 8 * 7)),
          initialValue: _date,
          validator: (d) => validateLmp(d, today: today),
          onChanged: (d) => _date = d,
        ),
      ];

  List<Widget> _babyFields(DateTime today) {
    final c = context.dekapColors;
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: Text('Jumlah bayi',
            style: DekapType.label.copyWith(color: c.inputLabel)),
      ),
      const SizedBox(height: DekapSpace.s2),
      SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 1, label: Text('Tunggal')),
            ButtonSegment(value: 2, label: Text('Kembar 2')),
            ButtonSegment(value: 3, label: Text('Kembar 3')),
          ],
          selected: {_babyCount},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _babyCount = s.first),
        ),
      ),
      if (_babyCount > 1) ...[
        const SizedBox(height: DekapSpace.s2),
        Text(
          'Isi data bayi pertama dulu. Data kembarannya bisa dilengkapi di profil anak.',
          style: DekapType.bodySm.copyWith(color: c.foregroundMuted),
        ),
      ],
      const SizedBox(height: DekapSpace.s5),
      DateField(
        key: const Key('date-field'),
        label: 'Tanggal lahir',
        firstDate: DateTime(today.year - 5, today.month, today.day),
        lastDate: today,
        initialValue: _date,
        validator: (d) => validatePastDate(d, today: today),
        onChanged: (d) => _date = d,
      ),
      const SizedBox(height: DekapSpace.s4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              key: const Key('ga-weeks'),
              controller: _gaWeeks,
              enabled: !_gaUnknown,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                  labelText: 'Usia kehamilan saat lahir', suffixText: 'minggu'),
              validator: _gaUnknown ? null : validateGestationalWeeks,
            ),
          ),
          const SizedBox(width: DekapSpace.s3),
          SizedBox(
            width: DekapSpace.s20 + DekapSpace.s8,
            child: TextFormField(
              controller: _gaDays,
              enabled: !_gaUnknown,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                  labelText: 'Lebih', hintText: '0', suffixText: 'hari'),
              validator: _gaUnknown ? null : validateGestationalDays,
            ),
          ),
        ],
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _gaUnknown,
        onChanged: (v) => setState(() {
          _gaUnknown = v ?? false;
          if (_gaUnknown) {
            _gaWeeks.clear();
            _gaDays.clear();
          }
        }),
        title: const Text('Saya tidak tahu usia kehamilan saat lahir'),
      ),
      const SizedBox(height: DekapSpace.s2),
      TextFormField(
        key: const Key('weight'),
        controller: _weight,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
            labelText: 'Berat lahir',
            hintText: 'Contoh: 1350',
            suffixText: 'gram'),
        validator: validateBirthWeight,
      ),
      const SizedBox(height: DekapSpace.s4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _length,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Panjang lahir',
                  hintText: 'Opsional',
                  suffixText: 'cm'),
              validator: validateOptionalMeasure,
            ),
          ),
          const SizedBox(width: DekapSpace.s3),
          Expanded(
            child: TextFormField(
              controller: _head,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Lingkar kepala',
                  hintText: 'Opsional',
                  suffixText: 'cm'),
              validator: validateOptionalMeasure,
            ),
          ),
        ],
      ),
    ];
  }

  Future<void> _submit(Phase phase, DateTime today) async {
    if (!_formKey.currentState!.validate()) return;
    final draft = ref.read(onboardingDraftProvider.notifier);

    switch (phase) {
      case Phase.promil:
        draft.setPromil(PromilData(
            lastPeriodStart: _date!, cycleLength: int.parse(_cycle.text)));
      case Phase.hamil:
        draft.setPregnancy(PregnancyData(lmp: _date!));
      case Phase.melahirkan:
        final weight = int.parse(_weight.text);
        if (isUnusualBirthWeight(weight) &&
            !await _confirmUnusualWeight(weight)) return;
        final baby = BabyData(
          birthDate: _date!,
          gestationalWeeks: _gaUnknown ? null : int.parse(_gaWeeks.text),
          gestationalDays: _gaUnknown ? 0 : int.tryParse(_gaDays.text) ?? 0,
          weightGram: weight,
          lengthCm: parseMeasure(_length.text),
          headCircumferenceCm: parseMeasure(_head.text),
          babyCount: _babyCount,
        );
        draft.setBaby(baby);
        if (baby.isPremature) {
          if (mounted) context.push(Routes.premature);
          return;
        }
    }

    setState(() => _saving = true);
    await draft.complete();
    if (mounted) context.go(Routes.home);
  }

  Future<bool> _confirmUnusualWeight(int gram) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apakah data ini benar?'),
        content: Text(
            'Berat lahir ${formatGram(gram)} jarang ditemui. Periksa lagi, atau simpan bila sudah benar.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Periksa lagi')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Sudah benar')),
        ],
      ),
    );
    return ok ?? false;
  }
}
