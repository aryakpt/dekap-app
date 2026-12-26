import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

typedef LogGroup = ({LogKind kind, int? baby});

DateTime _dayOf(DateTime at) => DateTime(at.year, at.month, at.day);

/// Sesi mendekap yang melewati tengah malam tercatat di kedua hari.
Iterable<DateTime> _daysOf(LogEntry entry) sync* {
  var day = _dayOf(entry.at);
  yield day;
  if (entry is! KmcSession) return;
  while ((day = addDays(day, 1)).isBefore(entry.endedAt)) {
    yield day;
  }
}

Map<DateTime, List<LogEntry>> logsByDay(Iterable<LogEntry> entries) {
  final days = <DateTime, List<LogEntry>>{};
  for (final entry in entries) {
    for (final day in _daysOf(entry)) {
      (days[day] ??= []).add(entry);
    }
  }
  return days;
}

Map<LogGroup, List<LogEntry>> groupLogs(Iterable<LogEntry> entries) {
  final sorted = entries.toList()
    ..sort((a, b) {
      final byKind = a.kind.index.compareTo(b.kind.index);
      if (byKind != 0) return byKind;
      final byBaby = (a.baby ?? 0).compareTo(b.baby ?? 0);
      return byBaby != 0 ? byBaby : b.at.compareTo(a.at);
    });
  final groups = <LogGroup, List<LogEntry>>{};
  for (final entry in sorted) {
    (groups[(kind: entry.kind, baby: entry.baby)] ??= []).add(entry);
  }
  return groups;
}
