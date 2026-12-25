import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/validators/log_validators.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class CareTargetsPage extends ConsumerStatefulWidget {
  const CareTargetsPage({super.key});

  @override
  ConsumerState<CareTargetsPage> createState() => _CareTargetsPageState();
}

class _CareTargetsPageState extends ConsumerState<CareTargetsPage> {
  final _form = GlobalKey<FormState>();
  late final CareTargets _initial = ref.read(babyTargetsProvider);
  late final _kmc = TextEditingController(
      text: _initial.kmc == null
          ? ''
          : formatUkuran(
              double.parse((_initial.kmc!.inMinutes / 60).toStringAsFixed(2))));
  late bool _perKg = _initial.milkMlPerKg != null;
  late final _milk = TextEditingController(
      text: '${_initial.milkMlPerKg ?? _initial.milkMlPerDay ?? ''}');
  bool _saving = false;
  bool _dirty = false;

  @override
  void dispose() {
    _kmc.dispose();
    _milk.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final hours = parseNumber(_kmc.text);
    final milk = int.tryParse(_milk.text);
    setState(() => _saving = true);
    final saved = await trySave(
        context,
        () => ref.read(careTargetsProvider.notifier).set(
            ref.read(selectedBabyProvider),
            CareTargets(
              kmc: hours == null
                  ? null
                  : Duration(minutes: (hours * 60).round()),
              milkMlPerDay: _perKg ? null : milk,
              milkMlPerKg: _perKg ? milk : null,
            )));
    if (!mounted) return;
    if (saved) return context.pop();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final baby = ref.watch(selectedBabyProvider);
    final weight = ref.watch(latestWeightProvider);
    final twins = ref.watch(babyCountProvider) > 1;
    return UnsavedGuard(
      dirty: _dirty,
      child: LogScaffold(
        title: twins ? 'Target harian Bayi $baby' : 'Target harian',
        primaryLabel: 'Simpan',
        onPrimary: _saving ? null : _save,
        children: [
          const DisclaimerBanner(
              text: 'Isi sesuai instruksi dokter atau bidan. Kosongkan kalau '
                  'tidak ada target.'),
          const SizedBox(height: DekapSpace.s4),
          DekapSurfaceCard(
            child: Form(
              key: _form,
              onChanged: () => setState(() => _dirty = true),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('target-kmc'),
                    controller: _kmc,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                        labelText: 'Mendekap (metode kanguru) per hari',
                        suffixText: 'jam'),
                    validator: (v) => validateRange(v,
                        min: 0.5, max: 24, unit: 'jam', optional: true),
                  ),
                  const SizedBox(height: DekapSpace.s4),
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('ml per hari')),
                      ButtonSegment(value: true, label: Text('ml per kg')),
                    ],
                    selected: {_perKg},
                    onSelectionChanged: (s) => setState(() {
                      _perKg = s.first;
                      _dirty = true;
                    }),
                  ),
                  const SizedBox(height: DekapSpace.s4),
                  TextFormField(
                    key: const Key('target-milk'),
                    controller: _milk,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Target minum',
                      suffixText: _perKg ? 'ml/kg/hari' : 'ml/hari',
                      helperMaxLines: 3,
                      helperText: !_perKg
                          ? null
                          : weight == null
                              ? 'Dihitung setelah berat bayi dicatat.'
                              : 'Dihitung dari berat terakhir '
                                  '${formatGram(weight)}.',
                    ),
                    validator: (v) => validateRange(v,
                        min: _perKg ? 10 : 5,
                        max: _perKg ? 250 : 2000,
                        unit: _perKg ? 'ml/kg' : 'ml',
                        optional: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
