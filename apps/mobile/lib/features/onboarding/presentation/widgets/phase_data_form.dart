import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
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
  static const _maxBabies = 3;
  final _babies = <_BabyFields>[];
  DateTime? _date;
  bool _gaUnknown = false;
  bool _gaEdited = false;
  int _babyCount = 1;
  bool _countLocked = false;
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
        _babies.addAll(data.babies.map(_BabyFields.from));
        _babyCount = data.babyCount;
        // Nomor saudara di Kenangan tidak boleh dipakai bayi lain.
        _countLocked = ref.read(savedProfileProvider)?.memories.any((r) =>
                r.loss!.siblingsRemain &&
                !r.endedAt.isBefore(data.birthDate)) ??
            false;
        _correctedAfterLimit = data.correctedAfterLimit;
        _nursingEndedAt = data.nursingEndedAt;
      case PregnancyData() || RecoveryData() || null:
        break;
    }
    for (var n = 1; _babies.length < _maxBabies; n++) {
      if (!_babies.any((b) => b.number == n)) _babies.add(_BabyFields(n));
    }
  }

  Iterable<_BabyFields> get _shown => _babies.take(_babyCount);

  @override
  void dispose() {
    for (final c in [_cycle, _gaWeeks, _gaDays]) {
      c.dispose();
    }
    for (final b in _babies) {
      b.dispose();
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
        final babies = [for (final b in _shown) b.toBaby()];
        for (final b in babies) {
          if (b.weightGram case final gram?
              when isUnusualBirthWeight(gram) &&
                  !await _confirmUnusualWeight(b)) {
            return null;
          }
        }
        if (!mounted) return null;
        final baby = BabyData.of(
          birthDate: _date!,
          gestationalWeeks: _gaUnknown ? null : int.parse(_gaWeeks.text),
          gestationalDays: _gaUnknown ? 0 : int.tryParse(_gaDays.text) ?? 0,
          babies: babies,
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
      if (!_countLocked) ...[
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
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Catatan harian dipisah untuk setiap bayi.',
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted),
            ),
          ),
        ],
        const SizedBox(height: DekapSpace.s5),
      ],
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
      for (final (i, baby) in _shown.indexed) ..._sizeFields(i, baby),
    ];
  }

  List<Widget> _sizeFields(int index, _BabyFields baby) {
    final c = context.dekapColors;
    final suffix = index == 0 ? '' : '-${index + 1}';
    return [
      if (_babyCount > 1) ...[
        const SizedBox(height: DekapSpace.s4),
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            header: true,
            child: Text('Bayi ${baby.number}',
                style: DekapType.title.copyWith(color: c.foreground)),
          ),
        ),
        const SizedBox(height: DekapSpace.s3),
      ],
      if (_babyCount > 1 || baby.hadName) ...[
        TextFormField(
          key: Key('baby-name$suffix'),
          controller: baby.name,
          maxLength: Baby.maxNameLength,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
              labelText: 'Nama panggilan', hintText: 'Opsional'),
          validator: (_) => _nameTaken(baby)
              ? 'Nama ini sama dengan saudaranya. Pakai nama lain.'
              : null,
        ),
        const SizedBox(height: DekapSpace.s2),
      ],
      TextFormField(
        key: Key('weight$suffix'),
        controller: baby.weight,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
            labelText: 'Berat lahir',
            hintText: 'Contoh: 1350',
            hintMaxLines: 2,
            helperText: baby.weightOptional ? 'Bisa dilengkapi nanti' : null,
            suffixText: 'gram'),
        validator: (value) =>
            baby.weightOptional && (value ?? '').trim().isEmpty
                ? null
                : validateBirthWeight(value),
      ),
      const SizedBox(height: DekapSpace.s4),
      FieldPair(
        first: TextFormField(
          key: Key('length$suffix'),
          controller: baby.length,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
              labelText: 'Panjang lahir',
              hintText: 'Opsional',
              suffixText: 'cm'),
          validator: validateOptionalMeasure,
        ),
        second: TextFormField(
          key: Key('head$suffix'),
          controller: baby.head,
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

  bool _nameTaken(_BabyFields baby) {
    final label = baby.toBaby().label.toLowerCase();
    return _shown
        .any((b) => b != baby && b.toBaby().label.toLowerCase() == label);
  }

  Future<bool> _confirmUnusualWeight(Baby baby) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apakah data ini benar?'),
        content: Text(
            'Berat lahir ${_babyCount > 1 ? '${baby.label} ' : ''}${formatGram(baby.weightGram!)} jarang ditemui. Periksa lagi, atau simpan bila sudah benar.'),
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

class _BabyFields {
  _BabyFields(this.number);

  _BabyFields.from(Baby baby)
      : number = baby.number,
        hadName = baby.name.isNotEmpty,
        nicu = baby.nicu,
        weightOptional = baby.weightGram == null {
    name.text = baby.name;
    weight.text = '${baby.weightGram ?? ''}';
    length.text = formatUkuran(baby.lengthCm);
    head.text = formatUkuran(baby.headCircumferenceCm);
  }

  final int number;
  bool hadName = false;
  NicuStatus? nicu;

  /// Profil kembar versi lama hanya punya ukuran bayi pertama.
  bool weightOptional = false;
  final name = TextEditingController();
  final weight = TextEditingController();
  final length = TextEditingController();
  final head = TextEditingController();

  Baby toBaby() => Baby(
        number: number,
        name: name.text.trim(),
        weightGram: int.tryParse(weight.text),
        lengthCm: parseMeasure(length.text),
        headCircumferenceCm: parseMeasure(head.text),
        nicu: nicu,
      );

  void dispose() {
    for (final c in [name, weight, length, head]) {
      c.dispose();
    }
  }
}
