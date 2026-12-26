import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/due_date_fields.dart';
import 'package:dekap/features/onboarding/presentation/widgets/field_pair.dart';
import 'package:dekap/features/onboarding/domain/usecases/suggest_phase_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PhaseDataForm extends ConsumerStatefulWidget {
  const PhaseDataForm(
      {super.key,
      required this.phase,
      this.initial,
      this.suggestion = const PhaseSuggestion(),
      this.lastPeriodFromLog = false,
      this.onChanged});

  final Phase phase;
  final PhaseData? initial;
  final PhaseSuggestion suggestion;
  final bool lastPeriodFromLog;
  final VoidCallback? onChanged;

  @override
  ConsumerState<PhaseDataForm> createState() => PhaseDataFormState();
}

class PhaseDataFormState extends ConsumerState<PhaseDataForm> {
  final _formKey = GlobalKey<FormState>();
  final _dueDate = GlobalKey<DueDateFieldsState>();
  final _cycle = TextEditingController(text: '28');
  final _gaWeeks = TextEditingController();
  final _gaDays = TextEditingController();
  final _weight = TextEditingController();
  final _length = TextEditingController();
  final _head = TextEditingController();
  DateTime? _date;
  bool _gaUnknown = false;
  bool _gaEdited = false;
  int _babyCount = 1;
  bool? _correctedAfterLimit;
  DateTime? _nursingEndedAt;

  @override
  void initState() {
    super.initState();
    final suggestion = widget.suggestion;
    _date = suggestion.date;
    if (suggestion.cycleLength case final cycle?) _cycle.text = '$cycle';
    switch (widget.initial ?? suggestion.baby) {
      case PromilData data:
        _date = data.lastPeriodStart;
        _cycle.text = '${data.cycleLength}';
      case BabyData data:
        _date = data.birthDate;
        _gaUnknown = data.gestationalWeeks == null;
        if (!_gaUnknown) {
          _gaWeeks.text = '${data.gestationalWeeks}';
          _gaDays.text = '${data.gestationalDays}';
        }
        _weight.text = '${data.weightGram}';
        _length.text = formatUkuran(data.lengthCm);
        _head.text = formatUkuran(data.headCircumferenceCm);
        _babyCount = data.babyCount;
        _correctedAfterLimit = data.correctedAfterLimit;
        _nursingEndedAt = data.nursingEndedAt;
      case PregnancyData() || RecoveryData() || null:
        break;
    }
  }

  @override
  void dispose() {
    for (final c in [_cycle, _gaWeeks, _gaDays, _weight, _length, _head]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<PhaseData?> submit() async {
    if (!_formKey.currentState!.validate()) return null;
    switch (widget.phase) {
      case Phase.promil:
        return PromilData(
            lastPeriodStart: _date!, cycleLength: int.parse(_cycle.text));
      case Phase.hamil:
        return PregnancyData.from(_dueDate.currentState!.basis!);
      case Phase.melahirkan:
        final weight = int.parse(_weight.text);
        if (isUnusualBirthWeight(weight) &&
            !await _confirmUnusualWeight(weight)) {
          return null;
        }
        final baby = BabyData(
          birthDate: _date!,
          gestationalWeeks: _gaUnknown ? null : int.parse(_gaWeeks.text),
          gestationalDays: _gaUnknown ? 0 : int.tryParse(_gaDays.text) ?? 0,
          weightGram: weight,
          lengthCm: parseMeasure(_length.text),
          headCircumferenceCm: parseMeasure(_head.text),
          babyCount: _babyCount,
          correctedAfterLimit: _correctedAfterLimit,
          nursingEndedAt: _nursingEndedAt,
        );
        // Tanggal lahir yang dikoreksi jadi di bawah 2 tahun menghapus pilihan.
        return ref.read(todayProvider).isBefore(correctedAgeLimit(baby))
            ? baby.withCorrectedAfterLimit(null)
            : baby;
      case Phase.pemulihan:
        return null;
    }
  }

  void _setBirthDate(DateTime date) {
    _date = date;
    final lmp = widget.suggestion.pregnancyLmp;
    if (lmp == null || _gaEdited || _gaUnknown) return;
    final age = gestationalAgeAtBirth(lmp, date);
    _gaWeeks.text = age == null ? '' : '${age.weeks}';
    _gaDays.text = age == null ? '' : '${age.days}';
  }

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return DekapSurfaceCard(
      padding: const EdgeInsets.all(DekapSpace.s5),
      child: Form(
        key: _formKey,
        onChanged: widget.onChanged,
        child: Column(
          children: switch (widget.phase) {
            Phase.promil => _promilFields(today),
            Phase.hamil => _pregnancyFields(today),
            Phase.melahirkan => _babyFields(today),
            Phase.pemulihan => const [],
          },
        ),
      ),
    );
  }

  List<Widget> _promilFields(DateTime today) => [
        if (widget.lastPeriodFromLog)
          InputDecorator(
            decoration: const InputDecoration(
              label: FieldLabel('Hari pertama haid terakhir'),
              helperText: 'Diambil dari catatan haid. Ubah lewat tab Catat.',
            ),
            child: Text(formatTanggal(_date!)),
          )
        else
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
            label: FieldLabel('Rata-rata panjang siklus'),
            suffixText: 'hari',
            helperText:
                'Tidak tahu? Biarkan 28 hari. Perkiraan mengikuti siklusmu setelah beberapa siklus tercatat.',
          ),
          validator: validateCycleLength,
        ),
      ];

  List<Widget> _pregnancyFields(DateTime today) => [
        DueDateFields(
          key: _dueDate,
          today: today,
          initial: switch ((widget.initial, widget.suggestion.dueDateBasis)) {
            (final PregnancyData data, _) => data,
            (_, final basis?) => PregnancyData.from(basis),
            _ => null,
          },
          onChanged: widget.onChanged,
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
      DekapSegmented<int>(
        options: const {1: 'Tunggal', 2: 'Kembar 2', 3: 'Kembar 3'},
        value: _babyCount,
        onChanged: (v) {
          setState(() => _babyCount = v);
          widget.onChanged?.call();
        },
      ),
      if (_babyCount > 1) ...[
        const SizedBox(height: DekapSpace.s2),
        Text(
          'Isi data bayi pertama. Catatan harian nanti dipisah untuk setiap bayi.',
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
        onChanged: _setBirthDate,
      ),
      const SizedBox(height: DekapSpace.s4),
      FieldPair(
        secondWidth: DekapSpace.s20 + DekapSpace.s8,
        first: TextFormField(
          key: const Key('ga-weeks'),
          controller: _gaWeeks,
          enabled: !_gaUnknown,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
              label: FieldLabel('Usia kehamilan saat lahir'),
              suffixText: 'minggu'),
          onChanged: (_) => _gaEdited = true,
          validator: _gaUnknown ? null : validateGestationalWeeks,
        ),
        second: TextFormField(
          controller: _gaDays,
          enabled: !_gaUnknown,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
              labelText: 'Lebih', hintText: '0', suffixText: 'hari'),
          onChanged: (_) => _gaEdited = true,
          validator: _gaUnknown ? null : validateGestationalDays,
        ),
      ),
      if (widget.suggestion.pregnancyLmp != null) ...[
        const SizedBox(height: DekapSpace.s2),
        Text(
          'Usia kehamilan dihitung dari perkiraan lahir setelah tanggal lahir dipilih. Ubah bila catatan dokter berbeda.',
          style: DekapType.bodySm.copyWith(color: c.foregroundMuted),
        ),
      ],
      FocusRing(
          child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _gaUnknown,
        onChanged: (v) {
          setState(() {
            _gaUnknown = v ?? false;
            if (_gaUnknown) {
              _gaWeeks.clear();
              _gaDays.clear();
            }
          });
          widget.onChanged?.call();
        },
        title: Text('Saya tidak tahu usia kehamilan saat lahir',
            style: DekapType.bodySm.copyWith(color: c.foreground)),
      )),
      if (widget.initial case final BabyData baby
          when baby.isPremature && !today.isBefore(correctedAgeLimit(baby)))
        FocusRing(
            child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _correctedAfterLimit ?? false,
          onChanged: (v) {
            setState(() => _correctedAfterLimit = v);
            widget.onChanged?.call();
          },
          title: Text('Tetap tampilkan usia koreksi setelah 2 tahun',
              style: DekapType.bodySm.copyWith(color: c.foreground)),
        )),
      const SizedBox(height: DekapSpace.s2),
      TextFormField(
        key: const Key('weight'),
        controller: _weight,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
            labelText: 'Berat lahir',
            hintText: 'Contoh: 1350',
            hintMaxLines: 2,
            suffixText: 'gram'),
        validator: validateBirthWeight,
      ),
      const SizedBox(height: DekapSpace.s4),
      FieldPair(
        first: TextFormField(
          controller: _length,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Panjang lahir',
              hintText: 'Opsional',
              suffixText: 'cm'),
          validator: validateOptionalMeasure,
        ),
        second: TextFormField(
          controller: _head,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Lingkar kepala',
              hintText: 'Opsional',
              suffixText: 'cm'),
          validator: validateOptionalMeasure,
        ),
      ),
    ];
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
