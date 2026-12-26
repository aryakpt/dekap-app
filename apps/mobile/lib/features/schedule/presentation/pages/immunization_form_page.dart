import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:dekap/features/schedule/presentation/widgets/visit_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ImmunizationFormPage extends ConsumerStatefulWidget {
  const ImmunizationFormPage({super.key, required this.month});

  final int month;

  @override
  ConsumerState<ImmunizationFormPage> createState() =>
      _ImmunizationFormPageState();
}

class _ImmunizationFormPageState extends ConsumerState<ImmunizationFormPage> {
  final _place = TextEditingController();
  late final List<VaccineDose> _missing = ref
      .read(immunizationPlanProvider)
      .firstWhere((v) => v.month == widget.month)
      .missing;
  late final _given = {
    for (final d in _missing)
      if (!d.regional) d
  };
  late DateTime _date = ref.read(todayProvider);
  bool _noDose = false;
  bool _saving = false;
  bool _dirty = false;

  @override
  void dispose() {
    _place.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_given.isEmpty) return setState(() => _noDose = true);
    setState(() => _saving = true);
    final now = ref.read(clockProvider)();
    final baby = ref.read(selectedBabyProvider);
    final at = daysBetween(_date, now) == 0
        ? now
        : DateTime(_date.year, _date.month, _date.day, 12);
    final saved = await trySave(
        context,
        () => ref.read(logbookProvider.notifier).apply(save: [
              for (final dose in _given)
                Immunization(
                    id: newLogId(LogKind.immunization),
                    at: at,
                    baby: baby,
                    dose: dose,
                    place: _place.text.trim())
            ]));
    if (!mounted) return;
    if (saved) return context.pop();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final babies = ref.watch(babiesProvider);
    final name = babies.length > 1
        ? babies
            .where((b) => b.number == ref.watch(selectedBabyProvider))
            .firstOrNull
            ?.label
        : null;
    return UnsavedGuard(
      dirty: _dirty && !_saving,
      child: LogScaffold(
        title: [
          'Imunisasi ${visitTitle(widget.month).toLowerCase()}',
          if (name != null) name,
        ].join(', '),
        primaryLabel: 'Simpan',
        onPrimary: _saving ? null : _save,
        children: [
          DekapSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Yang sudah diberikan',
                    style: DekapType.label.copyWith(color: c.inputLabel)),
                for (final dose in _missing)
                  FocusRing(
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(dose.label),
                      subtitle: dose.regional
                          ? const Text('Hanya di daerah tertentu')
                          : null,
                      value: _given.contains(dose),
                      onChanged: (on) => setState(() {
                        on! ? _given.add(dose) : _given.remove(dose);
                        _noDose = false;
                        _dirty = true;
                      }),
                    ),
                  ),
                if (_noDose)
                  Semantics(
                    liveRegion: true,
                    child: Text('Pilih minimal satu imunisasi.',
                        style: DekapType.bodySm.copyWith(color: c.error)),
                  ),
                const SizedBox(height: DekapSpace.s5),
                DateField(
                  key: const Key('given-date'),
                  label: 'Tanggal diberikan',
                  firstDate: ref.watch(savedProfileProvider)!.baby!.birthDate,
                  lastDate: ref.watch(todayProvider),
                  initialValue: _date,
                  onChanged: (d) => setState(() {
                    _date = d;
                    _dirty = true;
                  }),
                ),
                const SizedBox(height: DekapSpace.s4),
                TextField(
                  key: const Key('given-place'),
                  controller: _place,
                  maxLength: Immunization.maxPlaceLength,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Tempat',
                      hintText: 'Opsional, misalnya nama posyandu',
                      hintMaxLines: 2),
                  onChanged: (_) => setState(() => _dirty = true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
