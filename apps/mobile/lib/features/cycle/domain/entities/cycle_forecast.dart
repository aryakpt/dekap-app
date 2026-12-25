import 'dart:math';

import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';

enum DayMark { none, period, predictedPeriod, fertile, ovulation }

class CycleDay {
  const CycleDay({
    required this.cycleStart,
    required this.day,
    required this.shortest,
    required this.longest,
    this.projected = false,
  });

  final DateTime cycleStart;
  final int day;
  final int shortest;
  final int longest;
  final bool projected;

  DateRange? get fertile {
    if (shortest < CycleForecast.shortestFertileCycle) return null;
    final first = fertileWindow(cycleStart, cycleLength: shortest);
    final last = fertileWindow(cycleStart, cycleLength: longest);
    return DateRange(first.start, last.end);
  }

  DateTime? get ovulation => fertile == null || shortest != longest
      ? null
      : fertileWindow(cycleStart, cycleLength: shortest).ovulation;

  DateRange get nextPeriod =>
      DateRange(addDays(cycleStart, shortest), addDays(cycleStart, longest));

  int get overdueDays => max(0, day - 1 - longest);
}

class DateRange {
  const DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;

  bool contains(DateTime day) => !day.isBefore(start) && !day.isAfter(end);

  @override
  bool operator ==(Object other) =>
      other is DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'DateRange($start, $end)';
}

class CycleForecast {
  CycleForecast._({
    required this.periods,
    required this.lengths,
    required this.averageLength,
    required this.typicalPeriodDays,
    required this.today,
  });

  factory CycleForecast.from(List<Period> periods,
      {required int fallbackLength, required DateTime today}) {
    final sorted = [
      for (final p in periods)
        if (!p.start.isAfter(today)) p
    ]..sort((a, b) => a.start.compareTo(b.start));
    final lengths = [
      for (var i = 1; i < sorted.length; i++)
        daysBetween(sorted[i - 1].start, sorted[i].start)
    ].where((n) => n <= longestTrackedCycle).toList();
    final durations = [
      for (final p in sorted)
        if (p.durationDays case final n?) n
    ];
    final recent = _last(lengths);
    return CycleForecast._(
      periods: sorted,
      lengths: recent,
      averageLength: recent.length < 2 ? fallbackLength : _average(recent),
      typicalPeriodDays:
          durations.isEmpty ? defaultPeriodDays : _average(_last(durations)),
      today: today,
    );
  }

  static const cyclesConsidered = 6;
  static const cyclesForAccuracy = 3;
  static const defaultPeriodDays = 5;
  static const irregularVariation = 7;
  static const shortestFertileCycle = 20;
  static const projectedCycles = 3;

  /// Jeda lebih panjang dianggap ada haid yang tidak tercatat atau kehamilan.
  static const longestTrackedCycle = 90;

  final List<Period> periods;
  final List<int> lengths;
  final int averageLength;
  final int typicalPeriodDays;
  final DateTime today;

  static List<int> _last(List<int> values) =>
      values.sublist(max(0, values.length - cyclesConsidered));

  static int _average(List<int> values) =>
      (values.reduce((a, b) => a + b) / values.length).round();

  bool get usesFallback => lengths.length < 2;

  bool get needsMoreCycles => lengths.length < cyclesForAccuracy;

  bool get isIrregular =>
      lengths.length >= 2 &&
      lengths.reduce(max) - lengths.reduce(min) > irregularVariation;

  bool get shouldConsult =>
      isIrregular && lengths.reduce((a, b) => a + b) >= 90;

  int get _shortest => isIrregular ? lengths.reduce(min) : averageLength;

  int get _longest => isIrregular ? lengths.reduce(max) : averageLength;

  CycleDay? get current => dayOf(today);

  /// Jendela subur terdekat yang belum lewat.
  CycleDay? get upcoming {
    final now = current;
    final fertile = now?.fertile;
    if (now == null || fertile == null || now.overdueDays > 0) return null;
    if (!today.isAfter(fertile.end)) return now;
    return isIrregular ? null : dayOf(addDays(now.nextPeriod.start, 1));
  }

  CycleDay? dayOf(DateTime date) {
    final index = periods.lastIndexWhere((p) => !p.start.isAfter(date));
    if (index < 0) return null;
    final start = periods[index].start;
    final n = daysBetween(start, date) + 1;

    if (index < periods.length - 1) {
      final length = daysBetween(start, periods[index + 1].start);
      if (length <= longestTrackedCycle) return _day(start, n, length, length);
      return n > averageLength
          ? null
          : _day(start, n, averageLength, averageLength);
    }

    if (!date.isAfter(today)) {
      return n > longestTrackedCycle
          ? null
          : _day(start, n, _shortest, _longest);
    }
    if (daysBetween(start, today) > _longest) return null;
    if (n <= _longest) return _day(start, n, _shortest, _longest);
    if (isIrregular) return null;
    final cycle = (n - 1) ~/ averageLength;
    if (cycle > projectedCycles) return null;
    return CycleDay(
      cycleStart: addDays(start, cycle * averageLength),
      day: (n - 1) % averageLength + 1,
      shortest: averageLength,
      longest: averageLength,
      projected: true,
    );
  }

  Period? _loggedAt(CycleDay cycle) => cycle.projected
      ? null
      : periods.lastWhere((p) => p.start == cycle.cycleStart);

  bool isPeriodEndEstimated(CycleDay cycle) => _loggedAt(cycle)?.end == null;

  DateRange periodOf(CycleDay cycle) =>
      _span(_loggedAt(cycle) ?? Period(start: cycle.cycleStart));

  Period? loggedOn(DateTime day) =>
      periods.where((p) => _span(p).contains(day)).firstOrNull;

  DateRange _span(Period p) =>
      DateRange(p.start, p.end ?? addDays(p.start, typicalPeriodDays - 1));

  DayMark markOf(DateTime date) {
    final cycle = dayOf(date);
    if (cycle == null) return DayMark.none;
    final future = date.isAfter(today);

    if (periodOf(cycle).contains(date)) {
      return future || cycle.projected
          ? DayMark.predictedPeriod
          : DayMark.period;
    }
    if (cycle.ovulation == date) return DayMark.ovulation;
    if (cycle.fertile?.contains(date) ?? false) return DayMark.fertile;

    final isLatest = cycle.cycleStart == periods.last.start;
    if (isLatest && !date.isBefore(today) && cycle.nextPeriod.contains(date)) {
      return DayMark.predictedPeriod;
    }
    return DayMark.none;
  }

  CycleDay _day(DateTime start, int day, int shortest, int longest) => CycleDay(
      cycleStart: start, day: day, shortest: shortest, longest: longest);
}
