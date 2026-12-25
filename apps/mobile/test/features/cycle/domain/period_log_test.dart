import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/features/cycle/data/repositories/period_repository_impl.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/usecases/period_log.dart';
import 'package:dekap/features/cycle/domain/validators/period_validators.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/in_memory_document_store.dart';
import '../../../support/in_memory_period_store.dart';

final _today = DateTime(2026, 12, 25);

OnboardingProfile _profile(DateTime last) => OnboardingProfile.withData(
      consent: Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false),
      data: PromilData(lastPeriodStart: last, cycleLength: 30),
    );

void main() {
  late InMemoryPeriodStore store;
  late InMemoryDocumentStore documents;
  late OnboardingRepositoryImpl profiles;
  late PeriodLog log;

  setUp(() {
    store = InMemoryPeriodStore();
    documents = InMemoryDocumentStore();
    profiles = OnboardingRepositoryImpl(OnboardingLocalDataSource(documents));
    log = PeriodLog(PeriodRepositoryImpl(store), profiles);
  });

  test('catatan baru ikut menyimpan haid dari profil dan memperbarui profil',
      () async {
    final updated = await log.save(_profile(DateTime(2026, 11, 20)),
        Period(start: DateTime(2026, 12, 20), end: DateTime(2026, 12, 24)),
        today: _today);
    expect(store.dates, {'2026-11-20': null, '2026-12-20': '2026-12-24'});
    expect(updated.promil!.lastPeriodStart, DateTime(2026, 12, 20));
    expect(updated.promil!.cycleLength, 30);
    expect(
        profiles.getProfile()!.promil!.lastPeriodStart, DateTime(2026, 12, 20));
  });

  test('mengubah tanggal mulai mengganti catatan lama', () async {
    final old = Period(start: DateTime(2026, 12, 20));
    store = InMemoryPeriodStore({'2026-11-20': null, '2026-12-20': null});
    log = PeriodLog(PeriodRepositoryImpl(store), profiles);
    final updated = await log.save(
        _profile(old.start), Period(start: DateTime(2026, 12, 18)),
        replacing: old, today: _today);
    expect(store.dates.keys, ['2026-11-20', '2026-12-18']);
    expect(updated.promil!.lastPeriodStart, DateTime(2026, 12, 18));
  });

  test('menghapus haid terakhir memundurkan profil dan tidak muncul lagi',
      () async {
    store = InMemoryPeriodStore({'2026-11-20': null, '2026-12-20': null});
    log = PeriodLog(PeriodRepositoryImpl(store), profiles);
    final updated = await log.delete(_profile(DateTime(2026, 12, 20)),
        Period(start: DateTime(2026, 12, 20)));
    expect(store.dates.keys, ['2026-11-20']);
    expect(
        mergeWithProfile([Period(start: DateTime(2026, 11, 20))],
            updated.promil!.lastPeriodStart),
        hasLength(1));
  });

  test('catatan terakhir tidak bisa dihapus', () {
    final last = DateTime(2026, 12, 20);
    expect(() => log.delete(_profile(last), Period(start: last)),
        throwsArgumentError);
  });

  test('gagal menulis catatan tidak mengubah profil', () async {
    store.failing = true;
    final profile = _profile(DateTime(2026, 11, 20));
    await expectLater(
        log.save(profile, Period(start: DateTime(2026, 12, 20)), today: _today),
        throwsA(isA<StorageException>()));
    expect(profiles.getProfile(), isNull);
  });

  test('catatan tidak valid ditolak di domain, bukan hanya di form', () {
    expect(
        () => log.save(_profile(DateTime(2026, 11, 20)),
            Period(start: DateTime(2026, 12, 26)),
            today: _today),
        throwsArgumentError);
  });

  group('validasi', () {
    final others = [
      Period(start: DateTime(2026, 11, 20), end: DateTime(2026, 12, 2))
    ];
    String? start(DateTime? d) =>
        validatePeriodStart(d, others: others, today: _today);
    String? end(DateTime s, DateTime? e) =>
        validatePeriodEnd(s, e, others: others, today: _today);

    test('tanggal mulai', () {
      expect(start(null), isNotNull);
      expect(start(DateTime(2026, 12, 26)), contains('setelah hari ini'));
      expect(start(DateTime(2026, 11, 29)), contains('Terlalu dekat'));
      expect(start(DateTime(2026, 12, 1)), contains('Terlalu dekat'));
      expect(start(DateTime(2026, 11, 11)), contains('Terlalu dekat'));
      expect(start(DateTime(2026, 12, 3)), isNull);
      expect(start(DateTime(2026, 11, 10)), isNull);
    });

    test('tanggal selesai', () {
      final s = DateTime(2026, 12, 20);
      expect(end(s, null), isNotNull);
      expect(end(s, DateTime(2026, 12, 19)), contains('sebelum'));
      expect(end(s, DateTime(2026, 12, 26)), contains('setelah hari ini'));
      expect(end(s, s), isNull);
      expect(end(DateTime(2026, 11, 5), DateTime(2026, 11, 20)),
          contains('Bertumpuk'));
      expect(end(DateTime(2026, 9, 1), DateTime(2026, 10, 1)),
          contains('30 hari'));
    });
  });
}
