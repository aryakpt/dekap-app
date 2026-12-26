import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/milk_storage.dart';
import 'package:dekap/features/logbook/domain/validators/log_validators.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/date_time_field.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter/services.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class LogFormPage extends ConsumerStatefulWidget {
  const LogFormPage({super.key, required this.kind, this.editing});

  final LogKind kind;
  final LogEntry? editing;

  @override
  ConsumerState<LogFormPage> createState() => _LogFormPageState();
}

class _LogFormPageState extends ConsumerState<LogFormPage> {
  static const _gap = SizedBox(height: DekapSpace.s4);
  static const _smallGap = SizedBox(height: DekapSpace.s2);

  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _third = TextEditingController();
  late DateTime _at = widget.editing?.at ?? ref.read(clockProvider)();
  late List<int> _babies = [
    widget.editing?.baby ?? ref.read(selectedBabyProvider)
  ];

  BreastSide _lastSide = BreastSide.left;
  MilkSource _source = MilkSource.expressed;
  MilkLocation _location = MilkLocation.fridge;
  bool _storeMilk = false;
  DiaperType _diaper = DiaperType.wet;
  StoolColor? _color;
  StoolConsistency? _consistency;
  HomeTest _test = HomeTest.pregnancy;
  HomeTestResult _result = HomeTestResult.negative;
  Set<Symptom> _symptoms = {};
  String? _error;
  bool _saving = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    switch (widget.editing) {
      case Nursing e:
        _first.text = _minutes(e.left);
        _second.text = _minutes(e.right);
        _lastSide = e.lastSide;
      case BottleFeed e:
        _first.text = '${e.ml}';
        _source = e.source;
      case Pumping e:
        _first.text = '${e.leftMl}';
        _second.text = '${e.rightMl}';
        _third.text = e.duration == null ? '' : _minutes(e.duration!);
      case Diaper e:
        _diaper = e.type;
        _color = e.color;
        _consistency = e.consistency;
      case KmcSession e:
        _first.text = '${e.duration.inHours}';
        _second.text = '${e.duration.inMinutes % 60}';
      case GrowthMeasurement e:
        _first.text = '${e.weightGram ?? ''}';
        _second.text = formatUkuran(e.lengthCm);
        _third.text = formatUkuran(e.headCm);
      case BasalTemperature e:
        _first.text = formatUkuran(e.celsius);
      case TestResult e:
        _test = e.test;
        _result = e.result;
      case SymptomNote e:
        _symptoms = {...e.symptoms};
        _first.text = e.note;
      case _:
        break;
    }
  }

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    _third.dispose();
    super.dispose();
  }

  void _change(VoidCallback edit) => setState(() {
        edit();
        _dirty = true;
      });

  static String _minutes(Duration d) => '${(d.inSeconds / 60).round()}';
  static int _int(TextEditingController c) => int.tryParse(c.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final now = ref.watch(clockProvider)();
    final babies = ref.watch(babiesProvider);
    final birth = ref.watch(savedProfileProvider)?.baby?.birthDate;
    final c = context.dekapColors;
    return UnsavedGuard(
      dirty: _dirty,
      child: LogScaffold(
        title: widget.editing == null ? kind.label : 'Ubah ${kind.label}',
        kind: kind,
        primaryLabel: 'Simpan',
        onPrimary: _saving ? null : _save,
        children: [
          DekapSurfaceCard(
            child: Form(
              key: _form,
              onChanged: () => _change(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (kind.perBaby && babies.length > 1) ...[
                    const _FieldLabel('Untuk'),
                    BabyChoice(
                      babies: babies,
                      selected: _babies,
                      allowAll:
                          widget.editing == null && kind != LogKind.growth,
                      onChanged: (b) => _change(() => _babies = b),
                    ),
                    _gap,
                  ],
                  DateTimeField(
                    initialValue: _at,
                    now: now,
                    firstDate: birth ?? addDays(now, -365),
                    timeLabel: switch (kind) {
                      LogKind.nursing || LogKind.kmc => 'Jam mulai',
                      LogKind.milkBag => 'Jam diperah',
                      _ => 'Jam',
                    },
                    onChanged: (d) => _at = d,
                  ),
                  _gap,
                  ..._fields(),
                  if (_error != null) ...[
                    _smallGap,
                    Semantics(
                      liveRegion: true,
                      child: Text(_error!,
                          style: DekapType.bodySm.copyWith(color: c.error)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (widget.editing != null) ...[
            _gap,
            TextButton(
                onPressed: _saving ? null : _delete,
                style: DekapButtonStyles.destructiveText(context),
                child: const Text('Hapus catatan')),
          ],
        ],
      ),
    );
  }

  List<Widget> _fields() => switch (widget.kind) {
        LogKind.nursing => [
            _number('left', 'Sisi kiri', 'menit', _first, max: 180),
            _gap,
            _number('right', 'Sisi kanan', 'menit', _second, max: 180),
            _gap,
            const _FieldLabel('Sisi terakhir'),
            _choice(BreastSide.values, _lastSide, (s) => s.label,
                (s) => _lastSide = s),
          ],
        LogKind.bottle => [
            _number('ml', _babies.length > 1 ? 'Jumlah per bayi' : 'Jumlah',
                'ml', _first,
                min: 1, max: 500, optional: false),
            _gap,
            const _FieldLabel('Isi botol'),
            _choice(
                MilkSource.values, _source, (s) => s.label, (s) => _source = s),
          ],
        LogKind.pumping => [
            _number('left', 'Kiri', 'ml', _first, max: 1000),
            _gap,
            _number('right', 'Kanan', 'ml', _second, max: 1000),
            _gap,
            _number('duration', 'Lama', 'menit', _third,
                min: 1, max: 180, helper: 'Opsional'),
            if (widget.editing == null) ...[
              FocusRing(
                  child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Simpan sebagai stok ASI perah'),
                value: _storeMilk,
                onChanged: (v) => _change(() => _storeMilk = v),
              )),
              if (_storeMilk) _locationChoice(),
            ],
          ],
        LogKind.milkBag => [
            _number('ml', 'Isi kantong', 'ml', _first,
                min: 1, max: 1000, optional: false),
            _gap,
            const _FieldLabel('Disimpan di'),
            _locationChoice(),
          ],
        LogKind.diaper => [
            const _FieldLabel('Jenis'),
            _choice(
                DiaperType.values, _diaper, (t) => t.label, (t) => _diaper = t),
            if (_diaper != DiaperType.wet) ...[
              _gap,
              const _FieldLabel('Warna (opsional)'),
              _choice(
                  StoolColor.values, _color, (t) => t.label, (t) => _color = t,
                  onCleared: () => _color = null),
              _gap,
              const _FieldLabel('Konsistensi (opsional)'),
              _choice(StoolConsistency.values, _consistency, (t) => t.label,
                  (t) => _consistency = t,
                  onCleared: () => _consistency = null),
            ],
          ],
        LogKind.kmc => [
            _number('hours', 'Lama', 'jam', _first, max: 24),
            _gap,
            _number('minutes', 'Lebih', 'menit', _second, max: 59),
          ],
        LogKind.growth => [
            _number('weight', 'Berat', 'gram', _first, min: 200, max: 40000),
            _gap,
            _number('length', 'Panjang', 'cm', _second,
                min: 20, max: 130, decimal: true),
            _gap,
            _number('head', 'Lingkar kepala', 'cm', _third,
                min: 15, max: 65, decimal: true),
          ],
        LogKind.temperature => [
            _number('celsius', 'Suhu', '°C', _first,
                min: 34, max: 42, decimal: true, optional: false),
          ],
        LogKind.testResult => [
            const _FieldLabel('Tes'),
            _choice(HomeTest.values, _test, (t) => t.label, (t) => _test = t),
            _gap,
            const _FieldLabel('Hasil'),
            _choice(HomeTestResult.values, _result, (t) => t.label,
                (t) => _result = t),
          ],
        LogKind.symptom => [
            const _FieldLabel('Yang dirasakan'),
            Wrap(
              spacing: DekapSpace.s2,
              runSpacing: DekapSpace.s2,
              children: [
                for (final s in Symptom.values)
                  if (s != Symptom.clearMucus ||
                      ref.read(savedProfileProvider)?.phase != Phase.pemulihan)
                    FilterChip(
                      label: Text(s.label),
                      selected: _symptoms.contains(s),
                      onSelected: (on) => _change(
                          () => on ? _symptoms.add(s) : _symptoms.remove(s)),
                    ),
              ],
            ),
            _gap,
            TextFormField(
              key: const Key('log-note'),
              controller: _first,
              maxLines: 4,
              minLines: 2,
              maxLength: 500,
              decoration: const InputDecoration(labelText: 'Catatan'),
            ),
          ],
        _ => const [],
      };

  Widget _locationChoice() => _choice(
      MilkLocation.values, _location, (l) => l.label, (l) => _location = l);

  Widget _choice<T>(List<T> values, T? selected, String Function(T) label,
          ValueChanged<T> onChanged,
          {VoidCallback? onCleared}) =>
      Wrap(
        spacing: DekapSpace.s2,
        runSpacing: DekapSpace.s2,
        children: [
          for (final v in values)
            ChoiceChip(
              label: Text(label(v)),
              selected: v == selected,
              onSelected: (on) => _change(() {
                if (on) {
                  onChanged(v);
                } else {
                  onCleared?.call();
                }
              }),
            ),
        ],
      );

  Widget _number(String key, String label, String unit,
          TextEditingController controller,
          {num min = 0,
          required num max,
          bool optional = true,
          bool decimal = false,
          String? helper}) =>
      TextFormField(
        key: Key('log-$key'),
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          decimal
              ? FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))
              : FilteringTextInputFormatter.digitsOnly,
        ],
        decoration: InputDecoration(
            labelText: label, suffixText: unit, helperText: helper),
        validator: (v) => validateRange(v,
            min: min, max: max, unit: unit, optional: optional),
      );

  String? _check() {
    final now = ref.read(clockProvider)();
    switch (widget.kind) {
      case LogKind.nursing:
        if (_int(_first) + _int(_second) == 0) {
          return 'Isi lama menyusui minimal di satu sisi.';
        }
      case LogKind.pumping:
        if (_int(_first) + _int(_second) == 0) {
          return 'Isi jumlah ASI minimal di satu sisi.';
        }
      case LogKind.kmc:
        final length = _kmcLength;
        if (length == Duration.zero) return 'Isi lama mendekap.';
        if (length > const Duration(hours: 24)) {
          return 'Lama mendekap maksimal 24 jam.';
        }
        if (_at.add(length).isAfter(now)) {
          return 'Jam mulai ditambah lama mendekap melewati waktu sekarang.';
        }
      case LogKind.growth:
        if ([_first, _second, _third].every((c) => c.text.trim().isEmpty)) {
          return 'Isi minimal satu ukuran.';
        }
      case LogKind.symptom:
        if (_symptoms.isEmpty && _first.text.trim().isEmpty) {
          return 'Pilih gejala atau tulis catatan.';
        }
      case _:
        break;
    }
    return null;
  }

  Duration get _kmcLength =>
      Duration(hours: _int(_first), minutes: _int(_second));

  String? _unusual() {
    if (widget.kind == LogKind.temperature) {
      final celsius = parseNumber(_first.text)!;
      return isUnusualTemperature(celsius)
          ? 'Suhu ${formatUkuran(celsius)} °C jarang untuk suhu basal.'
          : null;
    }
    if (widget.kind == LogKind.growth && _first.text.isNotEmpty) {
      return isUnusualWeightChange(_int(_first), previous: _weightBefore())
          ? 'Berat ${formatGram(_int(_first))} jauh berbeda dari biasanya.'
          : null;
    }
    return null;
  }

  int? _weightBefore() {
    for (final e in ref.read(activeLogsProvider)) {
      if (e is GrowthMeasurement &&
          e.baby == _babies.first &&
          e.id != widget.editing?.id &&
          e.weightGram != null &&
          e.at.isBefore(_at) &&
          _at.difference(e.at) <= const Duration(days: 30)) {
        return e.weightGram;
      }
    }
    return null;
  }

  List<LogEntry> _entries() {
    final kind = widget.kind;
    final editing = widget.editing;
    String id() => editing?.id ?? newLogId(kind);
    return switch (kind) {
      LogKind.nursing => [
          for (final b in _babies)
            Nursing(
                id: id(),
                at: _at,
                baby: b,
                left: Duration(minutes: _int(_first)),
                right: Duration(minutes: _int(_second)),
                lastSide: _lastSide),
        ],
      LogKind.bottle => [
          for (final b in _babies)
            BottleFeed(
                id: id(), at: _at, baby: b, ml: _int(_first), source: _source),
        ],
      LogKind.pumping => [
          Pumping(
              id: id(),
              at: _at,
              leftMl: _int(_first),
              rightMl: _int(_second),
              duration:
                  _third.text.isEmpty ? null : Duration(minutes: _int(_third))),
          if (editing == null && _storeMilk) _bag(_int(_first) + _int(_second)),
        ],
      LogKind.milkBag => [_bag(_int(_first))],
      LogKind.diaper => [
          for (final b in _babies)
            Diaper(
                id: id(),
                at: _at,
                baby: b,
                type: _diaper,
                color: _diaper == DiaperType.wet ? null : _color,
                consistency: _diaper == DiaperType.wet ? null : _consistency),
        ],
      LogKind.kmc => [
          for (final b in _babies)
            KmcSession(
                id: id(), at: _at, baby: b, endedAt: _at.add(_kmcLength)),
        ],
      LogKind.growth => [
          GrowthMeasurement(
              id: id(),
              at: _at,
              baby: _babies.first,
              weightGram: int.tryParse(_first.text),
              lengthCm: parseNumber(_second.text),
              headCm: parseNumber(_third.text)),
        ],
      LogKind.temperature => [
          BasalTemperature(
              id: id(), at: _at, celsius: parseNumber(_first.text)!),
        ],
      LogKind.testResult => [
          TestResult(id: id(), at: _at, test: _test, result: _result),
        ],
      LogKind.symptom => [
          SymptomNote(
              id: id(), at: _at, symptoms: _symptoms, note: _first.text.trim()),
        ],
      LogKind.kick ||
      LogKind.contraction ||
      LogKind.supplement ||
      LogKind.immunization =>
        const [],
    };
  }

  MilkBag _bag(int ml) => MilkBag(
      id: newLogId(LogKind.milkBag),
      at: _at,
      ml: ml,
      location: _location,
      expiresAt: milkExpiry(_at, _location));

  Future<void> _save() async {
    final valid = _form.currentState!.validate();
    final error = valid ? _check() : null;
    setState(() => _error = error);
    if (!valid || error != null) return;
    final unusual = _unusual();
    if (unusual != null) {
      final ok = await confirmAction(context,
          title: 'Apakah data ini benar?',
          body: '$unusual Periksa lagi, atau simpan bila sudah benar.',
          confirm: 'Sudah benar',
          cancel: 'Periksa lagi');
      if (!ok || !mounted) return;
    }
    setState(() => _saving = true);
    final saved = await trySave(context,
        () => ref.read(logbookProvider.notifier).apply(save: _entries()));
    if (!mounted) return;
    if (!saved) return setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Catatan disimpan')));
    context.pop();
  }

  Future<void> _delete() async {
    final deleted = await deleteLog(context, ref, widget.editing!);
    if (deleted && mounted) context.pop();
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: DekapSpace.s2),
        child: Text(text,
            style: DekapType.label
                .copyWith(color: context.dekapColors.inputLabel)),
      );
}
