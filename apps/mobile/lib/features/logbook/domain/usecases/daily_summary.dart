import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Sesi yang melewati tengah malam dibagi ke dua hari.
Duration kmcOn(DateTime day, Iterable<KmcSession> sessions) {
  final start = DateTime(day.year, day.month, day.day);
  final end = addDays(start, 1);
  var total = Duration.zero;
  for (final s in sessions) {
    final from = s.at.isBefore(start) ? start : s.at;
    final to = s.endedAt.isAfter(end) ? end : s.endedAt;
    if (to.isAfter(from)) total += to.difference(from);
  }
  return total;
}

int bottleMlOn(DateTime day, Iterable<BottleFeed> feeds) => feeds
    .where((f) => isSameDay(f.at, day))
    .fold(0, (sum, feed) => sum + feed.ml);

int percentOf(num done, num target) =>
    target <= 0 ? 0 : (done / target * 100).round();

({int wet, int dirty}) diapersLast24Hours(
    Iterable<Diaper> diapers, DateTime now) {
  var wet = 0;
  var dirty = 0;
  for (final d in diapers) {
    if (d.at.isAfter(now) ||
        now.difference(d.at) >= const Duration(hours: 24)) {
      continue;
    }
    if (d.type != DiaperType.dirty) wet++;
    if (d.type != DiaperType.wet) dirty++;
  }
  return (wet: wet, dirty: dirty);
}

/// Hari berturut-turut sampai hari ini; hari ini yang belum dicatat tidak
/// memutus rangkaian.
int intakeStreak(Iterable<SupplementIntake> intakes, DateTime today) {
  final days = {
    for (final i in intakes) DateTime(i.at.year, i.at.month, i.at.day)
  };
  var day = DateTime(today.year, today.month, today.day);
  if (!days.contains(day)) day = addDays(day, -1);
  var streak = 0;
  while (days.contains(day)) {
    streak++;
    day = addDays(day, -1);
  }
  return streak;
}
