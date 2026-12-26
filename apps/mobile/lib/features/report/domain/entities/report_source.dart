import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

/// Satu fase, atau satu Kenangan, beserta catatan dari masa itu.
class ReportSource {
  const ReportSource(
      {required this.records,
      required this.lastDay,
      required this.logs,
      this.periods = const [],
      this.isCurrent = false,
      this.loss});

  final List<PhaseData> records;
  final DateTime lastDay;
  final List<LogEntry> logs;
  final List<Period> periods;
  final bool isCurrent;
  final Loss? loss;

  List<Baby> get babies => [
        for (final r in records)
          if (r is BabyData) ...r.babies
      ];
}

class ReportRequest {
  const ReportRequest(
      {required this.source,
      required this.to,
      this.from,
      this.baby,
      this.excluded = const {},
      this.withPeriods = true,
      this.withNote = false});

  final ReportSource source;

  /// Kosong berarti sejak catatan pertama.
  final DateTime? from;
  final DateTime to;
  final int? baby;
  final Set<LogKind> excluded;
  final bool withPeriods;
  final bool withNote;
}
