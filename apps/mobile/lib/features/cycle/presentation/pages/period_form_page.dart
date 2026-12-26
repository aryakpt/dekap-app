import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/validators/period_validators.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/onboarding/presentation/widgets/date_field.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class PeriodFormArgs {
  const PeriodFormArgs({this.period, this.start});

  final Period? period;
  final DateTime? start;
}

class PeriodFormPage extends ConsumerStatefulWidget {
  const PeriodFormPage({super.key, this.args = const PeriodFormArgs()});

  final PeriodFormArgs args;

  @override
  ConsumerState<PeriodFormPage> createState() => _PeriodFormPageState();
}

class _PeriodFormPageState extends ConsumerState<PeriodFormPage> {
  final _form = GlobalKey<FormState>();
  late final Period? _editing = widget.args.period;
  late DateTime? _start =
      _editing?.start ?? widget.args.start ?? ref.read(todayProvider);
  late DateTime? _end = _editing?.end;
  late bool _finished = _end != null;
  bool _saving = false;
  bool _dirty = false;

  int? get _duration => !_finished || _start == null || _end == null
      ? null
      : Period(start: _start!, end: _end).durationDays;

  @override
  Widget build(BuildContext context) {
    final forecast = ref.watch(cycleForecastProvider);
    if (forecast == null) return const Scaffold();
    final today = ref.watch(todayProvider);
    final others = [...forecast.periods]..remove(_editing);
    final firstDate = DateTime(today.year - 5, today.month, today.day);

    return UnsavedGuard(
        dirty: _dirty,
        child: OnboardingScaffold(
          title: _editing == null ? 'Catat haid' : 'Ubah catatan haid',
          description:
              'Dipakai untuk memperkirakan haid dan masa subur berikutnya.',
          primaryLabel: 'Simpan',
          onPrimary: _saving ? null : _save,
          children: [
            DekapSurfaceCard(
              child: Form(
                key: _form,
                onChanged: () => setState(() => _dirty = true),
                child: Column(
                  children: [
                    DateField(
                      key: const Key('period-start'),
                      label: 'Hari pertama haid',
                      firstDate: firstDate,
                      lastDate: today,
                      initialValue: _start,
                      validator: (d) =>
                          validatePeriodStart(d, others: others, today: today),
                      onChanged: (d) => setState(() => _start = d),
                    ),
                    const SizedBox(height: DekapSpace.s2),
                    FocusRing(
                        child: SwitchListTile(
                      key: const Key('period-finished'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Haid sudah selesai'),
                      value: _finished,
                      onChanged: (v) => setState(() {
                        _finished = v;
                        _dirty = true;
                      }),
                    )),
                    if (_finished) ...[
                      const SizedBox(height: DekapSpace.s2),
                      DateField(
                        key: const Key('period-end'),
                        label: 'Hari terakhir haid',
                        firstDate: firstDate,
                        lastDate: today,
                        initialPickerDate: _start == null
                            ? null
                            : addDays(_start!, forecast.typicalPeriodDays - 1),
                        initialValue: _end,
                        validator: (d) => validatePeriodEnd(_start, d,
                            others: others, today: today),
                        onChanged: (d) => setState(() => _end = d),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if ((_duration ?? 0) > longPeriodDays) ...[
              const SizedBox(height: DekapSpace.s4),
              const DisclaimerBanner(
                  text:
                      'Haid lebih dari $longPeriodDays hari sebaiknya dibicarakan dengan bidan atau dokter.'),
            ],
            if (_editing != null && others.isNotEmpty) ...[
              const SizedBox(height: DekapSpace.s4),
              TextButton(
                  style: DekapButtonStyles.destructiveText(context),
                  onPressed: _saving ? null : _delete,
                  child: const Text('Hapus catatan')),
            ],
          ],
        ));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final period = Period(start: _start!, end: _finished ? _end : null);
    await _commit(
      () => ref
          .read(loggedPeriodsProvider.notifier)
          .save(period, replacing: _editing),
      done: 'Catatan haid disimpan',
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan ini?'),
        content: Text(
            'Haid ${formatTanggal(_editing!.start)} akan dihapus dan perkiraan dihitung ulang.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              style: DekapButtonStyles.destructive(context),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _commit(
      () => ref.read(loggedPeriodsProvider.notifier).delete(_editing!),
      done: 'Catatan haid dihapus',
      failed: 'Data belum terhapus.',
    );
  }

  Future<void> _commit(Future<void> Function() action,
      {required String done, String failed = 'Data belum tersimpan.'}) async {
    setState(() => _saving = true);
    final saved = await trySave(context, action, failureMessage: failed);
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(done)));
    context.pop();
  }
}
