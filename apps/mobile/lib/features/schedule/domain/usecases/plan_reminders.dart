import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/entities/reminder_settings.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';

/// iOS menyimpan paling banyak 64 notifikasi terjadwal per aplikasi.
const maxScheduled = 60;
const _maxDated = 40;
const supplementDays = 30;
const _targetDays = 7;
const _immunizationHour = 9;

const genericNotification = 'Ada pengingat untukmu. Ketuk untuk melihatnya.';

typedef _Item = ({DateTime at, String text});

DateTime atMinute(DateTime day, int minutes) =>
    DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

/// [logs] hanya catatan yang aktif, [milkTargets] target ml per nomor bayi.
List<AppNotification> planReminders({
  required DateTime now,
  required PhaseData? data,
  required ReminderSettings settings,
  required List<Appointment> appointments,
  required List<LogEntry> logs,
  required Map<int, int> milkTargets,
}) {
  final dated = [
    ..._appointments(appointments),
    if (data is BabyData) ...[
      if (settings.immunization) ..._immunization(data, logs, now),
      if (settings.milkExpiry) ..._milkExpiry(logs),
    ],
  ];
  final daily = [
    if (data is PromilData || data is PregnancyData)
      ..._supplements(settings, logs, now),
    if (data is BabyData && settings.milkTarget != null)
      ..._milkTarget(data, settings.milkTarget!, logs, milkTargets, now),
  ];

  List<_Item> upcoming(List<_Item> items, int max) =>
      (items.where((i) => i.at.isAfter(now)).toList()
            ..sort((a, b) => a.at.compareTo(b.at)))
          .take(max)
          .toList();

  final first = upcoming(dated, _maxDated);
  final all = [...first, ...upcoming(daily, maxScheduled - first.length)]
    ..sort((a, b) => a.at.compareTo(b.at));
  if (settings.showDetails) {
    return [for (final i in all) AppNotification(at: i.at, body: i.text)];
  }
  return [
    for (final at in {for (final i in all) i.at})
      AppNotification(at: at, body: genericNotification)
  ];
}

Iterable<_Item> _appointments(List<Appointment> appointments) sync* {
  for (final a in appointments) {
    if (!a.remind) continue;
    for (final lead in const [Duration(days: 1), Duration(hours: 2)]) {
      final at = a.at.subtract(lead);
      final day = daysBetween(at, a.at) == 0 ? 'Hari ini' : 'Besok';
      yield (at: at, text: '$day pukul ${formatJam(a.at)}: ${a.title}');
    }
  }
}

Iterable<_Item> _immunization(
    BabyData data, List<LogEntry> logs, DateTime now) sync* {
  final plans = {
    for (final baby in data.babies)
      if (!baby.inNicu)
        baby: immunizationPlan(data.birthDate,
            given: logs
                .whereType<Immunization>()
                .where((i) => i.baby == baby.number),
            today: now)
  };
  if (plans.isEmpty) return;
  for (final (i, visit) in plans.values.first.indexed) {
    final babies = [
      for (final MapEntry(:key, :value) in plans.entries)
        if (value[i].needsVisit) key
    ];
    if (babies.isEmpty) continue;
    final who = data.babies.length > 1 ? ' ${babyNames(babies)}' : '';
    final what = 'imunisasi usia ${visit.month} bulan$who';
    yield (
      at: atMinute(addDays(visit.date, -3), _immunizationHour * 60),
      text: '3 hari lagi: $what'
    );
    yield (
      at: atMinute(visit.date, _immunizationHour * 60),
      text: 'Hari ini: $what'
    );
  }
}

Iterable<_Item> _milkExpiry(List<LogEntry> logs) sync* {
  for (final bag in logs.whereType<MilkBag>()) {
    if (!bag.isStored) continue;
    final short = bag.thawed || bag.location == MilkLocation.room;
    yield (
      at: bag.expiresAt
          .subtract(short ? const Duration(hours: 1) : const Duration(days: 1)),
      text: 'ASI perah ${bag.ml} ml kedaluwarsa '
          '${short ? '1 jam lagi' : 'besok'}'
    );
  }
}

Iterable<_Item> _supplements(
    ReminderSettings settings, List<LogEntry> logs, DateTime now) sync* {
  final taken = {
    for (final i in logs.whereType<SupplementIntake>())
      if (isSameDay(i.at, now)) i.type
  };
  for (var day = 0; day < supplementDays; day++) {
    for (final MapEntry(:key, :value) in settings.supplements.entries) {
      if (day == 0 && taken.contains(key)) continue;
      yield (
        at: atMinute(addDays(now, day), value),
        text: 'Waktunya minum ${key.label.toLowerCase()}'
      );
    }
  }
}

Map<Baby, int> remainingMilk(BabyData data, Map<int, int> targets,
        Iterable<LogEntry> logs, DateTime day) =>
    {
      for (final baby in data.babies)
        if (targets[baby.number] case final target?)
          if (target -
                  bottleMlOn(
                      day,
                      logs
                          .whereType<BottleFeed>()
                          .where((f) => f.baby == baby.number))
              case final rest when rest > 0)
            baby: rest
    };

String describeRemaining(BabyData data, Map<Baby, int> remaining) =>
    data.babies.length == 1
        ? 'Sisa ${remaining.values.first} ml dari target minum hari ini'
        : 'Sisa target minum hari ini: ${[
            for (final MapEntry(:key, :value) in remaining.entries)
              '${key.label} $value ml'
          ].join(', ')}';

Iterable<_Item> _milkTarget(BabyData data, int time, List<LogEntry> logs,
    Map<int, int> targets, DateTime now) sync* {
  for (var day = 0; day < _targetDays; day++) {
    final date = addDays(now, day);
    final remaining = remainingMilk(data, targets, logs, date);
    if (remaining.isEmpty) continue;
    yield (at: atMinute(date, time), text: describeRemaining(data, remaining));
  }
}
