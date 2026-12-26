import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/features/logbook/data/models/log_entry_model.dart';
import 'package:dekap/features/logbook/data/repositories/logbook_repository_impl.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_log_store.dart';

void main() {
  final at = DateTime(2026, 12, 25, 8, 30);
  final end = at.add(const Duration(minutes: 20));
  final all = <LogEntry>[
    KickSession(
        id: '1',
        at: at,
        endedAt: end,
        count: 6,
        target: 10,
        limit: const Duration(hours: 2)),
    Contraction(id: '2', at: at, endedAt: end),
    SupplementIntake(id: '3', at: at, type: SupplementType.folicAcid),
    Nursing(
        id: '4',
        at: at,
        baby: 2,
        left: const Duration(minutes: 5),
        right: Duration.zero,
        lastSide: BreastSide.left),
    BottleFeed(id: '5', at: at, baby: 1, ml: 60, source: MilkSource.donor),
    Pumping(id: '6', at: at, leftMl: 40, rightMl: 50),
    MilkBag(
        id: '7',
        at: at,
        ml: 90,
        location: MilkLocation.fridge,
        expiresAt: end,
        thawed: true,
        status: MilkStatus.used,
        closedAt: end),
    Diaper(
        id: '8',
        at: at,
        baby: 1,
        type: DiaperType.mixed,
        color: StoolColor.yellow),
    KmcSession(id: '9', at: at, baby: 1, endedAt: end),
    GrowthMeasurement(id: '10', at: at, baby: 1, weightGram: 1650, headCm: 30),
    Immunization(
        id: 'im',
        at: at,
        baby: 1,
        dose: VaccineDose.dpt1,
        place: 'Posyandu Melati'),
    BasalTemperature(id: '11', at: at, celsius: 36.6),
    TestResult(
        id: '12',
        at: at,
        test: HomeTest.ovulation,
        result: HomeTestResult.unclear),
    SymptomNote(
        id: '13', at: at, symptoms: const {Symptom.nausea}, note: 'pagi'),
  ];

  test('semua jenis catatan tersimpan dan terbaca utuh', () async {
    expect(all.map((e) => e.kind).toSet(), LogKind.values.toSet());
    final repo =
        LogbookRepositoryImpl(InMemoryLogStore(), InMemoryDocumentStore());
    await repo.apply(save: all);
    final read = repo.getEntries();
    expect(read.map((e) => LogEntryModel.toRow(e)).toSet(),
        all.map((e) => LogEntryModel.toRow(e)).toSet());
    expect(read.every((e) => e.at == at), isTrue);
  });

  test('waktu disimpan dalam UTC', () {
    expect(LogEntryModel.toRow(all.first).at, endsWith('Z'));
  });

  test('jenis yang tidak dikenal dilewati, bukan membuat gagal', () {
    const row = LogRow(
        id: 'x', kind: 'masa_depan', at: '2026-12-25T00:00:00Z', body: '{}');
    expect(LogEntryModel.fromRow(row), isNull);
  });

  test('timer, target, dan daftar persiapan bertahan lalu terhapus', () async {
    final docs = InMemoryDocumentStore();
    LogbookRepositoryImpl open() =>
        LogbookRepositoryImpl(InMemoryLogStore(), docs);
    await open().saveTimers({
      LogKind.kick: KickTimer(startedAt: at, count: 4),
      LogKind.contraction: ContractionTimer(startedAt: at),
      LogKind.kmc: KmcTimer(startedAt: at, babies: const [1, 2]),
      LogKind.nursing:
          NursingTimer.start(at, const [1], BreastSide.right).pause(end),
    });
    await open().saveTargets({
      2: const CareTargets(kmc: Duration(hours: 8), milkMlPerKg: 150),
    });
    await open().saveChecklist({'lab'});

    final timers = open().getTimers();
    expect(timers, hasLength(4));
    expect((timers[LogKind.kick]! as KickTimer).count, 4);
    expect((timers[LogKind.kmc]! as KmcTimer).babies, [1, 2]);
    final nursing = timers[LogKind.nursing]! as NursingTimer;
    expect(nursing.isPaused, isTrue);
    expect(nursing.right, const Duration(minutes: 20));
    expect(open().getTargets()[2]!.kmc, const Duration(hours: 8));
    expect(open().getChecklist(), {'lab'});

    await open().clear();
    expect(open().getTimers(), isEmpty);
    expect(open().getTargets(), isEmpty);
    expect(open().getChecklist(), isEmpty);
  });
}
