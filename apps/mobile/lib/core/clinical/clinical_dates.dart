class WeeksDays {
  const WeeksDays(this.weeks, this.days);

  factory WeeksDays.fromDays(int totalDays) =>
      WeeksDays(totalDays ~/ 7, totalDays % 7);

  final int weeks;
  final int days;

  int get totalDays => weeks * 7 + days;

  String get label => weeks == 0
      ? '$days hari'
      : days == 0
          ? '$weeks minggu'
          : '$weeks minggu $days hari';

  @override
  bool operator ==(Object other) =>
      other is WeeksDays && other.weeks == weeks && other.days == days;

  @override
  int get hashCode => Object.hash(weeks, days);

  @override
  String toString() => 'WeeksDays($weeks, $days)';
}

const pregnancyDays = 280;
const maxPregnancyDays = 44 * 7;
const prematureBeforeWeeks = 37;

int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// Tanggal 31 jatuh di hari terakhir pada bulan yang lebih pendek.
DateTime addMonths(DateTime date, int months) {
  final lastDay = DateTime(date.year, date.month + months + 1, 0).day;
  return DateTime(
      date.year, date.month + months, date.day > lastDay ? lastDay : date.day);
}

DateTime dueDateFromLmp(DateTime lmp) =>
    DateTime(lmp.year, lmp.month, lmp.day + pregnancyDays);

DateTime lmpFromDueDate(DateTime dueDate) => addDays(dueDate, -pregnancyDays);

WeeksDays gestationalAge(DateTime lmp, {required DateTime today}) =>
    WeeksDays.fromDays(daysBetween(lmp, today));

WeeksDays chronologicalAge(DateTime birthDate, {required DateTime today}) =>
    WeeksDays.fromDays(daysBetween(birthDate, today));

int trimesterOf(int weeks) => weeks < 14 ? 1 : (weeks < 28 ? 2 : 3);

bool isPremature(int gestationalWeeksAtBirth) =>
    gestationalWeeksAtBirth < prematureBeforeWeeks;

WeeksDays? correctedAge(
  DateTime birthDate, {
  required int gestationalWeeksAtBirth,
  int gestationalDaysAtBirth = 0,
  required DateTime today,
}) {
  if (!isPremature(gestationalWeeksAtBirth)) return null;
  final prematurity =
      pregnancyDays - (gestationalWeeksAtBirth * 7 + gestationalDaysAtBirth);
  final days = daysBetween(birthDate, today) - prematurity;
  return WeeksDays.fromDays(days < 0 ? 0 : days);
}

/// Usia koreksi baru bertambah setelah tanggal ini.
DateTime correctedAgeStart(DateTime birthDate,
        {required int gestationalWeeksAtBirth,
        int gestationalDaysAtBirth = 0}) =>
    addDays(birthDate,
        pregnancyDays - (gestationalWeeksAtBirth * 7 + gestationalDaysAtBirth));

const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

const lutealPhaseDays = 14;

class FertileWindow {
  const FertileWindow({required this.cycleStart, required this.ovulationDay});

  final DateTime cycleStart;
  final int ovulationDay;

  int get startDay => ovulationDay - 5;
  int get endDay => ovulationDay;
  DateTime get ovulation => _dayOf(ovulationDay);
  DateTime get start => _dayOf(startDay);
  DateTime get end => _dayOf(endDay);

  DateTime _dayOf(int day) =>
      DateTime(cycleStart.year, cycleStart.month, cycleStart.day + day - 1);
}

FertileWindow fertileWindow(DateTime cycleStart, {required int cycleLength}) =>
    FertileWindow(
        cycleStart: cycleStart, ovulationDay: cycleLength - lutealPhaseDays);
