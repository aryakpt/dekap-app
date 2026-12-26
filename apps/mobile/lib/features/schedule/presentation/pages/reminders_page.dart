import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/date_time_field.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/usecases/plan_reminders.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:dekap/features/schedule/presentation/widgets/notification_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class RemindersPage extends ConsumerWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final settings = ref.watch(reminderSettingsProvider);
    final baby = ref.watch(savedProfileProvider.select((p) => p?.phase)) ==
        Phase.melahirkan;
    final hasTarget = ref.watch(milkTargetsProvider).isNotEmpty;
    final inNicu = baby && ref.watch(babiesProvider).any((b) => b.inNicu);

    Future<void> save(ReminderSettings next, {bool ask = false}) async {
      final saved = await trySave(
          context, () => ref.read(reminderSettingsProvider.notifier).set(next));
      if (saved && ask) await askNotificationPermission(ref);
    }

    return LogScaffold(
      title: 'Atur pengingat',
      children: [
        const NotificationStatus(),
        DekapSurfaceCard(
          padding: const EdgeInsets.symmetric(
              horizontal: DekapSpace.s4, vertical: DekapSpace.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!baby)
                for (final type in SupplementType.values)
                  _TimedSwitch(
                    id: type.name,
                    title: type.label,
                    detail: 'Setiap hari, kecuali sudah dicatat minum',
                    time: settings.supplements[type],
                    defaultTime: ReminderSettings.defaultSupplementTime,
                    onChanged: (time) => save(
                        settings.withSupplement(type, time),
                        ask: settings.supplements[type] == null),
                  ),
              if (baby) ...[
                _Switch(
                  title: 'Imunisasi',
                  detail: '3 hari sebelum dan di hari jadwalnya, pukul 09.00'
                      '${inNicu ? '. Dijeda untuk bayi yang sedang dirawat.' : ''}',
                  value: settings.immunization,
                  onChanged: (on) =>
                      save(settings.withImmunization(on), ask: on),
                ),
                _Switch(
                  title: 'ASI perah hampir kedaluwarsa',
                  detail: 'Sehari sebelumnya untuk kulkas dan freezer, 1 jam '
                      'sebelumnya untuk suhu ruang dan ASI cair',
                  value: settings.milkExpiry,
                  onChanged: (on) => save(settings.withMilkExpiry(on), ask: on),
                ),
                _TimedSwitch(
                  id: 'milk-target',
                  title: 'Sisa target minum',
                  detail: hasTarget
                      ? 'Hanya kalau target hari itu belum tercapai'
                      : 'Isi target minum dulu supaya pengingat ini berjalan',
                  time: settings.milkTarget,
                  defaultTime: ReminderSettings.defaultMilkTargetTime,
                  onChanged: (time) => save(settings.withMilkTarget(time),
                      ask: settings.milkTarget == null),
                ),
                if (!hasTarget)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                        onPressed: () => context.push(Routes.careTargets),
                        child: const Text('Isi target harian')),
                  ),
              ],
            ],
          ),
        ),
        if (!baby) ...[
          const SizedBox(height: DekapSpace.s3),
          Text(
              'Pengingat harian dipasang untuk $supplementDays hari dan '
              'diperpanjang setiap kali Dekap dibuka.',
              style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
        ],
        const LogSectionTitle('Privasi'),
        DekapSurfaceCard(
          padding: const EdgeInsets.symmetric(
              horizontal: DekapSpace.s4, vertical: DekapSpace.s2),
          child: _Switch(
            title: 'Tampilkan isi pengingat',
            detail: settings.showDetails
                ? 'Isi pengingat bisa terbaca siapa pun yang melihat layar HP, '
                    'dan disimpan sistem di luar database terenkripsi Dekap.'
                : 'Notifikasi hanya bertuliskan "$genericNotification"',
            value: settings.showDetails,
            onChanged: (on) => save(settings.withShowDetails(on)),
          ),
        ),
      ],
    );
  }
}

class _Switch extends StatelessWidget {
  const _Switch(
      {required this.title,
      required this.detail,
      required this.value,
      required this.onChanged});

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FocusRing(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(detail),
          value: value,
          onChanged: onChanged,
        ),
      );
}

class _TimedSwitch extends ConsumerWidget {
  const _TimedSwitch(
      {required this.id,
      required this.title,
      required this.detail,
      required this.time,
      required this.defaultTime,
      required this.onChanged});

  final String id;
  final String title;
  final String detail;
  final int? time;
  final int defaultTime;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = this.time;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Switch(
          title: title,
          detail: detail,
          value: time != null,
          onChanged: (on) => onChanged(on ? defaultTime : null),
        ),
        if (time != null)
          TextButton.icon(
            key: Key('time-$id'),
            onPressed: () async {
              final picked = await pickTime(
                  context, TimeOfDay(hour: time ~/ 60, minute: time % 60));
              if (picked != null) onChanged(picked.hour * 60 + picked.minute);
            },
            icon: const Icon(Icons.schedule_rounded, size: DekapSize.iconSm),
            label: Text(
                'Pukul ${formatJam(atMinute(ref.watch(todayProvider), time))}'),
          ),
      ],
    );
  }
}
