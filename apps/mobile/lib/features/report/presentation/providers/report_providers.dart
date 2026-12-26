import 'dart:typed_data';

import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/share/printing_pdf_sharer.dart';
import 'package:dekap/features/cycle/presentation/providers/cycle_providers.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/report/data/pdf_report_renderer.dart';
import 'package:dekap/features/report/domain/entities/report.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';
import 'package:dekap/features/report/domain/usecases/report_sources.dart';
import 'package:dekap/features/report/presentation/mappers/build_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Isinya satu Kenangan bila [memory] diisi, selain itu semua fase.
final reportSourcesProvider =
    Provider.autoDispose.family<List<ReportSource>, DateTime?>((ref, memory) {
  final profile = ref.watch(savedProfileProvider);
  if (profile == null) return const [];
  final logs = ref.watch(logbookProvider);
  if (memory != null) {
    return [
      if (memorySource(profile, memory, logs: logs) case final source?) source
    ];
  }
  return reportSources(profile,
      logs: logs,
      activeLogs: ref.watch(activeLogsProvider),
      periods: ref.watch(loggedPeriodsProvider),
      today: ref.watch(todayProvider));
});

final reportRendererProvider = Provider<Future<Uint8List> Function(Report)>(
    (ref) => renderReportInBackground);

final sharePdfProvider = Provider((ref) => (ReportRequest request) async {
      final now = ref.read(clockProvider)();
      final bytes = await ref
          .read(reportRendererProvider)(buildReport(request, today: now));
      final date = now.toIso8601String().substring(0, 10);
      await ref
          .read(pdfSharerProvider)
          .share(bytes, filename: '$pdfPrefix$date.pdf');
    });
