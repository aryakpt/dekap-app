import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/core/widgets/unsaved_guard.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/date_time_field.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AppointmentFormPage extends ConsumerStatefulWidget {
  const AppointmentFormPage({super.key, this.editing});

  final Appointment? editing;

  @override
  ConsumerState<AppointmentFormPage> createState() =>
      _AppointmentFormPageState();
}

class _AppointmentFormPageState extends ConsumerState<AppointmentFormPage> {
  final _form = GlobalKey<FormState>();
  late final Phase _phase = ref.read(savedProfileProvider)!.phase;
  late final DateTime _now = ref.read(clockProvider)();
  late final _title = TextEditingController(
      text: widget.editing?.title ??
          switch (_phase) {
            Phase.hamil => 'Kontrol kehamilan',
            Phase.melahirkan => 'Kontrol bayi',
            Phase.promil || Phase.pemulihan => 'Kontrol',
          });
  late final _place = TextEditingController(text: widget.editing?.place);
  late DateTime _at =
      widget.editing?.at ?? addDays(_now, 1).add(const Duration(hours: 9));
  late int? _baby = widget.editing != null
      ? widget.editing!.baby
      : _phase == Phase.melahirkan
          ? ref.read(selectedBabyProvider)
          : null;
  late bool _remind = widget.editing?.remind ?? true;
  bool _saving = false;
  bool _dirty = false;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
        change();
        _dirty = true;
      });

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final editing = widget.editing;
    final saved = await trySave(
        context,
        () => ref.read(appointmentsProvider.notifier).put(Appointment(
              id: editing?.id ?? newId('appointment'),
              createdAt: editing?.createdAt ?? ref.read(clockProvider)(),
              phase: _phase,
              at: _at,
              title: _title.text.trim(),
              place: _place.text.trim(),
              baby: _baby,
              remind: _remind,
            )));
    if (saved && _remind) await askNotificationPermission(ref);
    if (!mounted) return;
    if (saved) return context.pop();
    setState(() => _saving = false);
  }

  Future<void> _delete(Appointment a) async {
    final ok = await confirmAction(context,
        title: 'Hapus jadwal ini?',
        body: '${a.title}, ${formatTanggalLengkap(a.at)} '
            'pukul ${formatJam(a.at)}. Pengingatnya ikut dihapus.',
        confirm: 'Hapus',
        destructive: true);
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    final deleted = await trySave(
        context, () => ref.read(appointmentsProvider.notifier).remove({a.id}),
        failureMessage: 'Data belum terhapus.');
    if (!mounted) return;
    if (deleted) return context.pop();
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final babies = ref.watch(babiesProvider);
    final editing = widget.editing;
    return UnsavedGuard(
      dirty: _dirty && !_saving,
      child: LogScaffold(
        title: editing == null ? 'Tambah jadwal' : 'Ubah jadwal',
        primaryLabel: 'Simpan',
        onPrimary: _saving ? null : _save,
        children: [
          DekapSurfaceCard(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_phase == Phase.melahirkan) ...[
                    Text('Untuk',
                        style: DekapType.label.copyWith(color: c.inputLabel)),
                    const SizedBox(height: DekapSpace.s2),
                    Wrap(
                      spacing: DekapSpace.s2,
                      runSpacing: DekapSpace.s2,
                      children: [
                        for (final baby in babies)
                          ChoiceChip(
                            label:
                                Text(babies.length > 1 ? baby.label : 'Bayi'),
                            selected: _baby == baby.number,
                            onSelected: (_) =>
                                _change(() => _baby = baby.number),
                          ),
                        ChoiceChip(
                          label: const Text('Ibu'),
                          selected: _baby == null,
                          onSelected: (_) => _change(() => _baby = null),
                        ),
                      ],
                    ),
                    const SizedBox(height: DekapSpace.s5),
                  ],
                  TextFormField(
                    key: const Key('appointment-title'),
                    controller: _title,
                    maxLength: Appointment.maxTitleLength,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Nama jadwal'),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Isi nama jadwalnya.' : null,
                    onChanged: (_) => _change(() {}),
                  ),
                  const SizedBox(height: DekapSpace.s2),
                  DateTimeField(
                    initialValue: _at,
                    firstDate: _at.isBefore(_now) ? _at : _now,
                    lastDate: DateTime(_now.year + 2, _now.month, _now.day),
                    now: _now,
                    validator: (value) =>
                        value == editing?.at || value.isAfter(_now)
                            ? null
                            : 'Pilih waktu setelah sekarang.',
                    onChanged: (value) => _change(() => _at = value),
                  ),
                  const SizedBox(height: DekapSpace.s4),
                  TextFormField(
                    key: const Key('appointment-place'),
                    controller: _place,
                    maxLength: Appointment.maxPlaceLength,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                        labelText: 'Tempat', hintText: 'Opsional'),
                    onChanged: (_) => _change(() {}),
                  ),
                  FocusRing(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Ingatkan aku'),
                      subtitle: const Text('Sehari dan 2 jam sebelumnya'),
                      value: _remind,
                      onChanged: (on) => _change(() => _remind = on),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (editing != null) ...[
            const SizedBox(height: DekapSpace.s3),
            TextButton(
              style: DekapButtonStyles.destructiveText(context),
              onPressed: _saving ? null : () => _delete(editing),
              child: const Text('Hapus jadwal'),
            ),
          ],
        ],
      ),
    );
  }
}
