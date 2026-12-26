import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/calendar/domain/entities/calendar_mark.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

CalendarMark pregnancyMark(PregnancyData data, DateTime day) {
  if (day == data.dueDate) return CalendarMark.dueDate;
  final elapsed = daysBetween(data.lmp, day);
  if (elapsed < 0 || elapsed > maxPregnancyDays) return CalendarMark.none;
  return switch (trimesterOf(elapsed ~/ 7)) {
    1 => CalendarMark.trimester1,
    2 => CalendarMark.trimester2,
    _ => CalendarMark.trimester3,
  };
}

CalendarMark babyMark(BabyData data, DateTime day) {
  if (day == data.birthDate) return CalendarMark.birth;
  if (day == correctedStartOf(data)) return CalendarMark.correctedStart;
  return completedMonthOn(data.birthDate, day) == null
      ? CalendarMark.none
      : CalendarMark.monthAge;
}

DateTime? correctedStartOf(BabyData data) => data.isPremature
    ? correctedAgeStart(data.birthDate,
        gestationalWeeksAtBirth: data.gestationalWeeks!,
        gestationalDaysAtBirth: data.gestationalDays)
    : null;

/// Lahir tanggal 31 genap sebulan di hari terakhir bulan yang lebih pendek.
int? completedMonthOn(DateTime birthDate, DateTime day) {
  final months = (day.year - birthDate.year) * 12 + day.month - birthDate.month;
  if (months < 1) return null;
  final lastDay = DateTime(day.year, day.month + 1, 0).day;
  final due = birthDate.day > lastDay ? lastDay : birthDate.day;
  return day.day == due ? months : null;
}
