import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';

/// Stok ASI perah adalah persediaan di rumah, bukan catatan kesehatan.
const _skipped = {LogKind.milkBag};

/// Terlama lebih dulu, supaya dibaca berurutan di kertas.
List<LogEntry> reportEntries(ReportRequest request) => [
      for (final e in request.source.logs)
        if (!_skipped.contains(e.kind) &&
            !request.excluded.contains(e.kind) &&
            isInRange(request, e.at) &&
            (e.baby == null || request.baby == null || e.baby == request.baby))
          e
    ]..sort((a, b) => a.at.compareTo(b.at));

List<Period> reportPeriods(ReportRequest request) => [
      if (request.withPeriods)
        for (final p in request.source.periods)
          if (isInRange(request, p.start) ||
              (p.end != null && isInRange(request, p.end!)))
            p
    ];

bool isInRange(ReportRequest request, DateTime at) =>
    at.isBefore(addDays(request.to, 1)) &&
    (request.from == null || !at.isBefore(request.from!));
