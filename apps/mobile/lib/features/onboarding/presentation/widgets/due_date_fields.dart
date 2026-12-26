import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/field_pair.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class DueDateFields extends StatefulWidget {
  const DueDateFields(
      {super.key, required this.today, this.initial, this.onChanged});

  final DateTime today;
  final PregnancyData? initial;
  final VoidCallback? onChanged;

  @override
  State<DueDateFields> createState() => DueDateFieldsState();
}

class DueDateFieldsState extends State<DueDateFields> {
  final _weeks = TextEditingController();
  final _days = TextEditingController();
  DueDateSource _source = DueDateSource.lastPeriod;
  DateTime? _lmp;
  DateTime? _scanDate;
  DateTime? _dueDate;

  DateTime get _today => widget.today;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) return;
    _source = initial.basis.source;
    for (final basis in [
      for (final c in initial.changes) c.previous,
      initial.basis,
    ]) {
      switch (basis.source) {
        case DueDateSource.lastPeriod:
          _lmp = basis.lmp;
        case DueDateSource.ultrasound:
          _scanDate = basis.scanDate;
          _weeks.text = '${basis.scanAge!.weeks}';
          _days.text = '${basis.scanAge!.days}';
        case DueDateSource.provider:
          _dueDate = basis.dueDate;
      }
    }
  }

  @override
  void dispose() {
    _weeks.dispose();
    _days.dispose();
    super.dispose();
  }

  int get _scanDays => int.tryParse(_days.text) ?? 0;

  String? _validateWeeks(String? value) => validateScanWeeks(value,
      days: _scanDays, scanDate: _scanDate, today: _today);

  /// Null selama isian belum lengkap atau belum valid.
  DueDateBasis? get basis => switch (_source) {
        DueDateSource.lastPeriod => validateLmp(_lmp, today: _today) == null
            ? DueDateBasis.lastPeriod(_lmp!)
            : null,
        DueDateSource.ultrasound =>
          validateScanDate(_scanDate, today: _today) == null &&
                  _validateWeeks(_weeks.text) == null &&
                  validateGestationalDays(_days.text) == null
              ? DueDateBasis.ultrasound(
                  _scanDate!, WeeksDays(int.parse(_weeks.text), _scanDays))
              : null,
        DueDateSource.provider =>
          validateDueDate(_dueDate, today: _today) == null
              ? DueDateBasis.provider(_dueDate!)
              : null,
      };

  void _update(VoidCallback change) {
    setState(change);
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Hitung dari',
            style: DekapType.label.copyWith(color: c.inputLabel)),
        const SizedBox(height: DekapSpace.s2),
        DekapSegmented<DueDateSource>(
          options: const {
            DueDateSource.lastPeriod: 'Haid terakhir',
            DueDateSource.ultrasound: 'Hasil USG',
            DueDateSource.provider: 'Tanggal dokter',
          },
          value: _source,
          onChanged: (v) => _update(() => _source = v),
        ),
        const SizedBox(height: DekapSpace.s5),
        ...switch (_source) {
          DueDateSource.lastPeriod => _lastPeriod(),
          DueDateSource.ultrasound => _ultrasound(),
          DueDateSource.provider => _provider(),
        },
        if (basis case final basis?) ...[
          const SizedBox(height: DekapSpace.s4),
          _Result(basis: basis, today: _today),
        ],
      ],
    );
  }

  List<Widget> _lastPeriod() => [
        DateField(
          key: const Key('date-field'),
          label: 'Hari pertama haid terakhir (HPHT)',
          helper:
              'Lupa tanggal pastinya? Isi perkiraan; nanti bisa diubah di tab Profil.',
          firstDate: addDays(_today, -maxLmpWeeksAgo * 7),
          lastDate: _today,
          initialPickerDate: addDays(_today, -8 * 7),
          initialValue: _lmp,
          validator: (d) => validateLmp(d, today: _today),
          onChanged: (d) => _update(() => _lmp = d),
        ),
      ];

  List<Widget> _ultrasound() => [
        DateField(
          key: const Key('scan-date'),
          label: 'Tanggal USG',
          firstDate: addDays(_today, -(maxLmpWeeksAgo - minScanWeeks) * 7),
          lastDate: _today,
          initialValue: _scanDate,
          validator: (d) => validateScanDate(d, today: _today),
          onChanged: (d) => _update(() => _scanDate = d),
        ),
        const SizedBox(height: DekapSpace.s4),
        FieldPair(
          secondWidth: DekapSpace.s20 + DekapSpace.s8,
          first: TextFormField(
            key: const Key('scan-weeks'),
            controller: _weeks,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
                label: FieldLabel('Usia kehamilan saat USG'),
                suffixText: 'minggu'),
            onChanged: (_) => setState(() {}),
            validator: _validateWeeks,
          ),
          second: TextFormField(
            key: const Key('scan-days'),
            controller: _days,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
                labelText: 'Lebih', hintText: '0', suffixText: 'hari'),
            onChanged: (_) => setState(() {}),
            validator: validateGestationalDays,
          ),
        ),
        const SizedBox(height: DekapSpace.s2),
        Text(
          'Lihat di lembar hasil USG. Angkanya sering ditulis seperti 12w3d, artinya 12 minggu 3 hari.',
          style: DekapType.bodySm
              .copyWith(color: context.dekapColors.foregroundMuted),
        ),
      ];

  List<Widget> _provider() => [
        DateField(
          key: const Key('due-date'),
          label: 'Perkiraan lahir (HPL)',
          helper: 'Isi tanggal yang diberikan dokter atau bidan.',
          firstDate: earliestDueDate(_today),
          lastDate: latestDueDate(_today),
          initialPickerDate: widget.initial?.dueDate ?? _today,
          initialValue: _dueDate,
          validator: (d) => validateDueDate(d, today: _today),
          onChanged: (d) => _update(() => _dueDate = d),
        ),
      ];
}

class _Result extends StatelessWidget {
  const _Result({required this.basis, required this.today});

  final DueDateBasis basis;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final tint = context.dekapDecor.butter;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(DekapSpace.insetMd),
        decoration: BoxDecoration(
          color: tint.background,
          borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.md)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Perkiraan lahir ${formatTanggal(basis.dueDate)}',
                style: DekapType.label.copyWith(color: tint.foreground)),
            Text(
                'Usia kehamilan sekarang ${gestationalAge(basis.lmp, today: today).label}',
                style: DekapType.bodySm.copyWith(color: tint.foreground)),
          ],
        ),
      ),
    );
  }
}
