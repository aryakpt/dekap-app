import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/contraction_pattern.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/profile/presentation/widgets/phase_details.dart';
import 'package:dekap/features/report/domain/entities/report.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';
import 'package:dekap/features/report/domain/usecases/report_entries.dart';

const _none = '–';

/// Dicatat berkali-kali sehari, jadi dicetak satu baris per hari.
const _frequent = {
  LogKind.supplement,
  LogKind.nursing,
  LogKind.bottle,
  LogKind.pumping,
  LogKind.diaper,
  LogKind.kmc,
};

/// Baris tabel tidak bisa terpotong ke halaman berikutnya.
const _maxPerRow = 25;

Report buildReport(ReportRequest request, {required DateTime today}) {
  final source = request.source;
  final entries = reportEntries(request);
  final hasBaby = source.babies.isNotEmpty;
  return Report(
    title: 'Catatan Dekap',
    period:
        formatRentang(request.from ?? _firstDay(request, entries), request.to),
    createdOn: formatTanggal(today),
    footer: '${hasBaby ? 'Dicatat oleh orang tua' : 'Dicatat sendiri oleh '
            'pengguna'}. Perkiraan, bukan diagnosis. Diskusikan dengan tenaga '
        'kesehatan.',
    facts: _facts(request),
    note: request.withNote ? source.loss?.note ?? '' : '',
    sections: [
      if (reportPeriods(request) case final periods when periods.isNotEmpty)
        ReportSection(
          title: 'Haid',
          columns: const ['Mulai', 'Selesai', 'Lama'],
          rows: [
            for (final p in periods)
              [
                formatTanggal(p.start),
                p.end == null ? _none : formatTanggal(p.end!),
                p.durationDays == null ? _none : '${p.durationDays} hari',
              ]
          ],
        ),
      if (_daily(request, entries) case final daily?) daily,
      for (final kind in LogKind.values)
        if ([
          for (final e in entries)
            if (e.kind == kind) e
        ]
            case final logs when logs.isNotEmpty)
          _section(kind, logs),
    ],
  );
}

String formatRentang(DateTime from, DateTime to) => isSameDay(from, to)
    ? formatTanggal(to)
    : '${formatTanggal(from)} – ${formatTanggal(to)}';

DateTime _firstDay(ReportRequest request, List<LogEntry> entries) => [
      for (final p in reportPeriods(request)) p.start,
      if (entries.isNotEmpty) entries.first.at,
      request.to,
    ].reduce((a, b) => a.isBefore(b) ? a : b);

List<(String, String)> _facts(ReportRequest request) {
  final source = request.source;
  final age = source.loss == null;
  final day = source.lastDay;
  return [
    if (source.loss?.date case final date?) ('Tanggal', formatTanggal(date)),
    for (final record in source.records)
      ...switch (record) {
        BabyData() => _babyFacts(record, request.baby, age ? day : null),
        PregnancyData() => [
            ('Fase', record.phase.label),
            if (age)
              (
                'Usia kehamilan pada ${formatTanggal(day)}',
                gestationalAge(record.lmp, today: day).label
              ),
            ...phaseDetails(record),
          ],
        _ => [('Fase', record.phase.label), ...phaseDetails(record)],
      },
  ];
}

List<(String, String)> _babyFacts(BabyData data, int? number, DateTime? day) {
  final baby = data.babyOf(number ?? data.babies.first.number);
  if (baby == null) return const [];
  final corrected = day == null || !usesCorrectedAge(data, day)
      ? null
      : correctedAge(data.birthDate,
          gestationalWeeksAtBirth: data.gestationalWeeks!,
          gestationalDaysAtBirth: data.gestationalDays,
          today: day);
  return [
    if (data.babyCount > 1 || baby.name.isNotEmpty) ('Bayi', baby.label),
    if (data.babyCount > 1) ('Jumlah bayi', 'Kembar ${data.babyCount}'),
    if (day != null)
      (
        'Usia sejak lahir pada ${formatTanggal(day)}',
        chronologicalAge(data.birthDate, today: day).label
      ),
    if (corrected != null)
      ('Usia koreksi pada ${formatTanggal(day!)}', corrected.label),
    for (final fact in phaseDetails(data.withBabies([baby])))
      if (fact.$2 != baby.name) fact,
  ];
}

ReportSection _section(LogKind kind, List<LogEntry> logs) {
  if (kind == LogKind.growth) return _growth(logs.cast<GrowthMeasurement>());
  if (_frequent.contains(kind)) {
    return ReportSection(
      title: kind.label,
      columns: const ['Tanggal', 'Rincian'],
      rows: [
        for (final MapEntry(key: day, value: all) in _byDay(logs).entries)
          for (var i = 0; i < all.length; i += _maxPerRow)
            [
              formatTanggal(day),
              all.skip(i).take(_maxPerRow).map(_inline).join('; '),
            ]
      ],
    );
  }
  return ReportSection(
    title: kind.label,
    columns: const ['Tanggal', 'Jam', 'Catatan', 'Keterangan'],
    rows: [
      for (final (i, e) in logs.indexed)
        [
          formatTanggal(e.at),
          formatJam(e.at),
          describeLog(e),
          _detail(e, i == 0 ? null : logs[i - 1]) ?? '',
        ]
    ],
  );
}

String _inline(LogEntry e) {
  final detail = logDetail(e);
  return '${formatJam(e.at)} ${describeLog(e)}'
      '${detail == null ? '' : ' ($detail)'}';
}

String? _detail(LogEntry entry, LogEntry? previous) {
  if (entry is! Contraction || previous is! Contraction) {
    return logDetail(entry);
  }
  final gap = contractionGap(entry, previous);
  return gap == null ? null : 'Jarak ${formatDurasi(gap)}';
}

ReportSection _growth(List<GrowthMeasurement> logs) {
  String cm(double? value) =>
      value == null ? _none : '${formatUkuran(value)} cm';
  final weights = [
    for (final e in logs)
      if (e.weightGram case final gram?) (e.at, gram.toDouble())
  ];
  return ReportSection(
    title: LogKind.growth.label,
    columns: const ['Tanggal', 'Berat', 'Panjang', 'Lingkar kepala'],
    rows: [
      for (final e in logs)
        [
          formatTanggal(e.at),
          e.weightGram == null ? _none : formatGram(e.weightGram!),
          cm(e.lengthCm),
          cm(e.headCm),
        ]
    ],
    chart: weights.isEmpty || isSameDay(weights.first.$1, weights.last.$1)
        ? null
        : ReportChart(unit: 'Berat (gram)', points: weights),
    hint: 'Hanya angka yang dicatat, tanpa kurva pembanding WHO atau Fenton.',
  );
}

ReportSection? _daily(ReportRequest request, List<LogEntry> entries) {
  List<T> all<T extends LogEntry>() => entries.whereType<T>().toList();
  final nursing = _byDay(all<Nursing>());
  final bottles = _byDay(all<BottleFeed>());
  final pumping = _byDay(all<Pumping>());
  final diapers = _byDay(all<Diaper>());
  final kmc = _kmcByDay(request);

  final columns = <(String, String? Function(DateTime))>[
    if (nursing.isNotEmpty)
      (
        LogKind.nursing.label,
        (day) => switch (nursing[day]) {
              final logs? => '${logs.length}x, '
                  '${formatDurasi(logs.fold(Duration.zero, (s, e) => s + e.total))}',
              _ => null,
            }
      ),
    if (bottles.isNotEmpty)
      (
        'Botol',
        (day) => switch (bottles[day]) {
              final logs? => '${logs.length}x, ${bottleMlOn(day, logs)} ml',
              _ => null,
            }
      ),
    if (diapers.isNotEmpty)
      (
        LogKind.diaper.label,
        (day) => switch (diapers[day]) {
              final logs? =>
                '${logs.where((d) => d.type != DiaperType.dirty).length} basah, '
                    '${logs.where((d) => d.type != DiaperType.wet).length} kotor',
              _ => null,
            }
      ),
    if (kmc.isNotEmpty)
      (
        LogKind.kmc.label,
        (day) => switch (kmc[day]) {
              final total? => formatDurasi(total),
              _ => null,
            }
      ),
    if (pumping.isNotEmpty)
      (
        LogKind.pumping.label,
        (day) => switch (pumping[day]) {
              final logs? => '${logs.fold(0, (s, e) => s + e.totalMl)} ml',
              _ => null,
            }
      ),
  ];
  if (columns.isEmpty) return null;
  final days = {
    ...nursing.keys,
    ...bottles.keys,
    ...diapers.keys,
    ...kmc.keys,
    ...pumping.keys
  }.toList()
    ..sort();
  return ReportSection(
    title: 'Ringkasan per hari',
    columns: ['Tanggal', for (final c in columns) c.$1],
    rows: [
      for (final day in days)
        [formatTanggal(day), for (final c in columns) c.$2(day) ?? _none]
    ],
    hint: 'Tanda $_none berarti tidak ada catatan, belum tentu tidak terjadi. '
        'Popok campur dihitung basah dan kotor.',
  );
}

Map<DateTime, List<T>> _byDay<T extends LogEntry>(List<T> logs) {
  final days = <DateTime, List<T>>{};
  for (final e in logs) {
    (days[DateTime(e.at.year, e.at.month, e.at.day)] ??= []).add(e);
  }
  return days;
}

/// Sesi yang melewati tengah malam tetap dihitung di hari kedua, juga saat
/// mulainya sebelum rentang.
Map<DateTime, Duration> _kmcByDay(ReportRequest request) {
  if (request.excluded.contains(LogKind.kmc)) return const {};
  final sessions = [
    for (final s in request.source.logs.whereType<KmcSession>())
      if (request.baby == null || s.baby == request.baby) s
  ];
  final byDay = <DateTime, List<KmcSession>>{};
  for (final s in sessions) {
    for (var day = DateTime(s.at.year, s.at.month, s.at.day);
        day.isBefore(s.endedAt) || isSameDay(day, s.at);
        day = addDays(day, 1)) {
      if (isInRange(request, day)) (byDay[day] ??= []).add(s);
    }
  }
  return {
    for (final MapEntry(key: day, value: logs) in byDay.entries)
      if (kmcOn(day, logs) case final total when total > Duration.zero)
        day: total
  };
}
