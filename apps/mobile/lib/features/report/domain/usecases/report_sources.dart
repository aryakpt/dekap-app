import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/usecases/period_log.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/memory_logs.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';

/// Fase sekarang lebih dulu, lalu riwayat dari yang terbaru. Kenangan tidak
/// ikut karena hanya dibuka dari halamannya sendiri.
List<ReportSource> reportSources(
  OnboardingProfile profile, {
  required List<LogEntry> logs,
  required List<LogEntry> activeLogs,
  required List<Period> periods,
  required DateTime today,
}) {
  final history = profile.history;
  return [
    ReportSource(
        records: [profile.data],
        lastDay: today,
        logs: activeLogs,
        periods: _periodsOf(profile.data, periods, null, today),
        isCurrent: true),
    for (final (i, r) in history.indexed.toList().reversed)
      if (!r.isMemory)
        _past(r, i == 0 ? null : history[i - 1].endedAt, logs, periods,
            profile.memories),
  ];
}

ReportSource? memorySource(OnboardingProfile profile, DateTime closedAt,
    {required List<LogEntry> logs}) {
  final records = [
    for (final r in profile.memories)
      if (r.loss!.closedAt == closedAt) r
  ];
  if (records.isEmpty) return null;
  return ReportSource(
      records: [for (final r in records) r.data],
      lastDay: _day(closedAt),
      logs: logsOfMemory(logs, records),
      loss: records.last.loss);
}

ReportSource _past(PhaseRecord record, DateTime? previousEnd,
    List<LogEntry> logs, List<Period> periods, Iterable<PhaseRecord> memories) {
  final data = record.data;
  final start = switch (data) {
    PregnancyData(:final earliestStart) => earliestStart,
    BabyData(:final birthDate) => birthDate,
    RecoveryData(:final startedAt) => startedAt,
    PromilData() => previousEnd,
  };
  final end = addDays(record.endedAt, 1);
  return ReportSource(
    records: [data],
    lastDay: _day(record.endedAt),
    logs: [
      for (final e in logs)
        if (e.kind.phases.contains(data.phase) &&
            e.at.isBefore(end) &&
            (start == null || !e.at.isBefore(start)) &&
            (e.baby == null ||
                data is! BabyData ||
                data.babyOf(e.baby!) != null) &&
            !memories.any((r) => belongsToRecord(e, r)))
          e
    ],
    periods: _periodsOf(data, periods, start, record.endedAt),
  );
}

List<Period> _periodsOf(
        PhaseData data, List<Period> all, DateTime? start, DateTime end) =>
    data is! PromilData
        ? const []
        : [
            for (final p in mergeWithProfile([
              for (final p in all)
                if (!p.start.isAfter(end)) p
            ], data.lastPeriodStart))
              if (start == null || !p.start.isBefore(start)) p
          ];

DateTime _day(DateTime at) => DateTime(at.year, at.month, at.day);
