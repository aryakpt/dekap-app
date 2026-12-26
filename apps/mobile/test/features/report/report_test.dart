import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/report/data/pdf_report_renderer.dart';
import 'package:dekap/features/report/domain/entities/report.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';
import 'package:dekap/features/report/domain/usecases/report_entries.dart';
import 'package:dekap/features/report/domain/usecases/report_sources.dart';
import 'package:dekap/features/report/presentation/mappers/build_report.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime(2026, 12, 26);
final _consent = Consent(acceptedAt: DateTime.utc(2026), analytics: false);
final _twins = BabyData.of(
    birthDate: DateTime(2026, 11, 1),
    gestationalWeeks: 32,
    babies: const [
      Baby(number: 1, name: 'Arka', weightGram: 1700),
      Baby(number: 2, name: 'Bima', weightGram: 1600),
    ]);

BottleFeed _bottle(DateTime at, {int baby = 1, int ml = 60}) => BottleFeed(
    id: 'b$at$baby', at: at, baby: baby, ml: ml, source: MilkSource.expressed);

KmcSession _kmc(DateTime at, Duration length) =>
    KmcSession(id: 'k$at', at: at, baby: 1, endedAt: at.add(length));

ReportSource _babySource(List<LogEntry> logs) => ReportSource(
    records: [_twins], lastDay: _today, logs: logs, isCurrent: true);

Report _build(ReportRequest r) => buildReport(r, today: _today);

ReportSection _sectionOf(Report r, String title) =>
    r.sections.singleWhere((s) => s.title == title);

ByteData _font(String name) =>
    ByteData.sublistView(File('assets/fonts/roboto/$name').readAsBytesSync());

Future<Uint8List> _render(Report r) => renderReport(r,
    regular: _font('Roboto-Regular.ttf'), bold: _font('Roboto-Bold.ttf'));

void main() {
  group('isi laporan', () {
    test('hanya bayi yang dipilih dan rentang yang dipilih', () {
      final request = ReportRequest(
          source: _babySource([
            _bottle(DateTime(2026, 12, 26, 23, 59)),
            _bottle(DateTime(2026, 12, 20)),
            _bottle(DateTime(2026, 12, 19, 23, 59)),
            _bottle(DateTime(2026, 12, 21), baby: 2),
          ]),
          from: DateTime(2026, 12, 20),
          to: _today,
          baby: 1);
      expect(reportEntries(request).map((e) => e.at),
          [DateTime(2026, 12, 20), DateTime(2026, 12, 26, 23, 59)]);
      final facts = _build(request).facts.map((f) => f.$2).join('|');
      expect(facts, contains('Arka'));
      expect(facts, isNot(contains('Bima')));
    });

    test('usia sejak lahir dan usia koreksi ikut tercetak', () {
      final facts = {
        for (final (label, value) in _build(ReportRequest(
                source: _babySource(const []), to: _today, baby: 1))
            .facts)
          label: value
      };
      expect(
          facts['Usia sejak lahir pada 26 Desember 2026'], '7 minggu 6 hari');
      expect(facts['Usia koreksi pada 26 Desember 2026'], '0 minggu');
      expect(facts['Jumlah bayi'], 'Kembar 2');
    });

    test('kanguru lewat tengah malam dibagi ke dua hari di ringkasan', () {
      final report = _build(ReportRequest(
          source: _babySource([
            _kmc(DateTime(2026, 12, 24, 23), const Duration(hours: 3)),
          ]),
          from: DateTime(2026, 12, 25),
          to: _today,
          baby: 1));
      expect(_sectionOf(report, 'Ringkasan per hari').rows, [
        ['25 Desember 2026', '2 jam']
      ]);
    });

    test('hari tanpa catatan ditandai, bukan ditulis nol', () {
      final report = _build(ReportRequest(
          source: _babySource([
            _bottle(DateTime(2026, 12, 25, 8)),
            _bottle(DateTime(2026, 12, 25, 11), ml: 40),
            Diaper(
                id: 'd',
                at: DateTime(2026, 12, 26, 8),
                baby: 1,
                type: DiaperType.mixed),
          ]),
          to: _today,
          baby: 1));
      expect(_sectionOf(report, 'Ringkasan per hari').rows, [
        ['25 Desember 2026', '2x, 100 ml', '–'],
        ['26 Desember 2026', '–', '1 basah, 1 kotor'],
      ]);
    });

    test('rincian yang sering dicatat digabung per hari dengan batas', () {
      final day = DateTime(2026, 12, 25);
      final report = _build(ReportRequest(
          source: _babySource([
            for (var m = 0; m < 30; m++) _bottle(day.add(Duration(minutes: m))),
          ]),
          to: _today,
          baby: 1));
      final rows = _sectionOf(report, 'Minum dari botol').rows;
      expect(rows.length, 2);
      expect(rows.last.last, startsWith('00.25 ASI perah 60 ml; 00.26'));
    });

    test('jenis yang tidak dicentang tidak tercetak di bagian mana pun', () {
      final report = _build(ReportRequest(
          source: _babySource([
            _bottle(DateTime(2026, 12, 25, 8)),
            _kmc(DateTime(2026, 12, 25, 9), const Duration(hours: 1)),
          ]),
          to: _today,
          baby: 1,
          excluded: const {LogKind.kmc, LogKind.bottle}));
      expect(report.sections, isEmpty);
    });

    test('grafik berat hanya bila ada dua hari pengukuran', () {
      GrowthMeasurement at(int day) => GrowthMeasurement(
          id: '$day',
          at: DateTime(2026, 12, day),
          baby: 1,
          weightGram: 2000 + day);
      ReportChart? chart(List<LogEntry> logs) => _sectionOf(
              _build(ReportRequest(
                  source: _babySource(logs), to: _today, baby: 1)),
              'Pertumbuhan')
          .chart;
      expect(chart([at(1)]), isNull);
      expect(chart([at(1), at(8)])!.points.length, 2);
    });
  });

  group('sumber', () {
    final loss = Loss(
        closedAt: DateTime(2026, 6, 10, 12),
        date: DateTime(2026, 6, 9),
        note: 'untuk kami saja');
    final profile = OnboardingProfile.withData(
      consent: _consent,
      data: _twins,
      history: [
        PhaseRecord(
            data: PregnancyData(lmp: DateTime(2026, 4, 1)),
            endedAt: DateTime(2026, 6, 10),
            loss: loss),
        PhaseRecord(
            data: PromilData(
                lastPeriodStart: DateTime(2026, 7, 1), cycleLength: 28),
            endedAt: DateTime(2026, 7, 20)),
      ],
    );
    SymptomNote note(DateTime at) => SymptomNote(id: '$at', at: at);
    SupplementIntake iron(DateTime at) =>
        SupplementIntake(id: '$at', at: at, type: SupplementType.iron);
    final logs = <LogEntry>[
      iron(DateTime(2026, 5, 1)),
      note(DateTime(2026, 7, 20, 21)),
      note(DateTime(2026, 7, 21)),
    ];

    test('Kenangan tidak muncul di daftar fase', () {
      final sources = reportSources(profile,
          logs: logs,
          activeLogs: const [],
          periods: [
            Period(start: DateTime(2026, 3, 1)),
            Period(start: DateTime(2026, 7, 1)),
          ],
          today: _today);
      expect(sources.map((s) => s.records.single.phase),
          [Phase.melahirkan, Phase.promil]);
      expect(sources.every((s) => s.loss == null), isTrue);
      expect(sources[1].logs.map((e) => e.at), [DateTime(2026, 7, 20, 21)]);
      expect(sources[1].periods.map((p) => p.start), [DateTime(2026, 7, 1)]);
    });

    test('Kenangan tanpa usia, dan catatan pribadi hanya bila diminta', () {
      final source = memorySource(profile, loss.closedAt, logs: logs)!;
      expect(source.logs.map((e) => e.at), [DateTime(2026, 5, 1)]);
      final to = source.lastDay;
      final plain = _build(ReportRequest(source: source, to: to));
      expect(plain.note, isEmpty);
      expect(plain.facts.any((f) => f.$1.startsWith('Usia')), isFalse);
      expect(_build(ReportRequest(source: source, to: to, withNote: true)).note,
          'untuk kami saja');
      expect(memorySource(profile, _today, logs: logs), isNull);
    });
  });

  group('file PDF', () {
    Report report(int days, {String note = ''}) {
      final from = addDays(_today, 1 - days);
      return _build(ReportRequest(
          source: _babySource([
            for (var d = 0; d < days; d++) ...[
              for (var h = 0; h < 8; h++)
                _bottle(addDays(from, d).add(Duration(hours: h * 3))),
              for (var h = 0; h < 6; h++)
                Diaper(
                    id: '$d$h',
                    at: addDays(from, d).add(Duration(hours: h * 4)),
                    baby: 1,
                    type: DiaperType.wet),
              _kmc(addDays(from, d).add(const Duration(hours: 9)),
                  const Duration(hours: 2)),
              GrowthMeasurement(
                  id: 'g$d',
                  at: addDays(from, d),
                  baby: 1,
                  weightGram: 1700 + d * 25),
            ],
            SymptomNote(id: 's', at: _today, note: note),
          ]),
          to: _today,
          baby: 1));
    }

    test('30 hari jadi dalam 10 detik dan di bawah 5 MB', () async {
      final watch = Stopwatch()..start();
      final bytes = await _render(report(30));
      expect(watch.elapsed, lessThan(const Duration(seconds: 10)));
      expect(bytes.length, lessThan(5 * 1024 * 1024));
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
      final out = Platform.environment['REPORT_OUT'];
      if (out != null) File(out).writeAsBytesSync(bytes);
    });

    test('catatan setahun tetap jadi', () async {
      final watch = Stopwatch()..start();
      final bytes = await _render(report(365));
      printOnFailure('${watch.elapsed} ${bytes.length}');
      if (Platform.environment['REPORT_OUT'] != null) {
        // ignore: avoid_print
        print('365 hari: ${watch.elapsed} ${bytes.length} byte');
      }
      expect(bytes.length, lessThan(5 * 1024 * 1024));
    });

    test('emoji, huruf lain, dan banyak baris tidak menggagalkan', () async {
      final base = report(1, note: '😢 نور ${'\n' * 400}“kutip”');
      final bytes = await _render(Report(
          title: base.title,
          period: base.period,
          createdOn: base.createdOn,
          footer: base.footer,
          facts: const [('Nama panggilan', '👶 نور')],
          sections: base.sections,
          note: 'a\n' * 500));
      expect(bytes, isNotEmpty);
    });

    test('skala grafik mencakup semua nilai', () {
      for (final values in [
        [1700.0, 2425.0],
        [3000.0, 3000.0],
        [2990.0, 3010.0],
        [500.0, 25000.0],
      ]) {
        final ticks = chartTicks(values);
        expect(ticks.length, inInclusiveRange(2, 8));
        expect(ticks.first, lessThanOrEqualTo(values.first));
        expect(ticks.last, greaterThanOrEqualTo(values.last));
      }
    });
  });
}
