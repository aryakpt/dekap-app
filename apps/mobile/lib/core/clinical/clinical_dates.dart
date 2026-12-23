class WeeksDays {
  const WeeksDays(this.weeks, this.days);

  factory WeeksDays.fromDays(int totalDays) =>
      WeeksDays(totalDays ~/ 7, totalDays % 7);

  final int weeks;
  final int days;

  String get label => days == 0 ? '$weeks minggu' : '$weeks minggu $days hari';

  @override
  bool operator ==(Object other) =>
      other is WeeksDays && other.weeks == weeks && other.days == days;

  @override
  int get hashCode => Object.hash(weeks, days);

  @override
  String toString() => 'WeeksDays($weeks, $days)';
}

const pregnancyDays = 280;
const prematureBeforeWeeks = 37;

int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;

DateTime dueDateFromLmp(DateTime lmp) =>
    DateTime(lmp.year, lmp.month, lmp.day + pregnancyDays);

WeeksDays gestationalAge(DateTime lmp, {required DateTime today}) =>
    WeeksDays.fromDays(daysBetween(lmp, today));

WeeksDays chronologicalAge(DateTime birthDate, {required DateTime today}) =>
    WeeksDays.fromDays(daysBetween(birthDate, today));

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
