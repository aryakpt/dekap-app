import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:dekap/features/onboarding/domain/usecases/corrected_age_policy.dart';
import 'package:dekap/features/onboarding/domain/usecases/suggest_phase_data.dart';
import 'package:dekap/features/profile/domain/usecases/switch_phase.dart';
import 'package:dekap/features/profile/domain/usecases/update_analytics_consent.dart';
import 'package:dekap/features/profile/domain/usecases/update_phase_data.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements OnboardingRepository {
  OnboardingProfile? saved;

  @override
  OnboardingProfile? getProfile() => saved;

  @override
  Future<void> saveProfile(OnboardingProfile profile) async => saved = profile;

  @override
  Future<void> clearProfile() async => saved = null;
}

void main() {
  final today = DateTime(2026, 12, 25);
  final consent =
      Consent(acceptedAt: DateTime.utc(2026, 12, 1), analytics: false);
  final promil =
      PromilData(lastPeriodStart: DateTime(2026, 12, 8), cycleLength: 30);
  final pregnancy = PregnancyData(lmp: DateTime(2026, 5, 1));
  final baby = BabyData(birthDate: DateTime(2026, 12, 20), weightGram: 2000);
  late _FakeRepository repo;

  setUp(() => repo = _FakeRepository());

  OnboardingProfile profile(PhaseData data,
          [List<PhaseRecord> history = const []]) =>
      OnboardingProfile.withData(
          consent: consent, data: data, history: history);

  group('SwitchPhase', () {
    test('mengarsipkan data fase lama', () async {
      final result =
          await SwitchPhase(repo)(profile(promil), pregnancy, today: today);
      expect(result.phase, Phase.hamil);
      expect(result.data, pregnancy);
      expect(result.history.single.data, promil);
      expect(result.history.single.endedAt, today);
      expect(repo.saved, same(result));
    });

    test('kembali dengan data yang sama tidak menggandakan riwayat', () async {
      final a =
          await SwitchPhase(repo)(profile(promil), pregnancy, today: today);
      final b = await SwitchPhase(repo)(a, promil, today: today);
      expect(b.history.map((r) => r.data), [pregnancy]);
    });

    test('data baru di fase yang pernah dijalani tidak menghapus yang lama',
        () async {
      final next = PregnancyData(lmp: DateTime(2026, 12, 8));
      final result = await SwitchPhase(repo)(
          profile(promil, [PhaseRecord(data: pregnancy, endedAt: today)]), next,
          today: today);
      expect(result.history.map((r) => r.data), [pregnancy, promil]);
    });

    test('menolak fase yang sama', () {
      expect(() => SwitchPhase(repo)(profile(promil), promil, today: today),
          throwsArgumentError);
    });
  });

  test('UpdatePhaseData mempertahankan riwayat dan menolak fase lain',
      () async {
    final current =
        profile(pregnancy, [PhaseRecord(data: promil, endedAt: today)]);
    final next = PregnancyData(lmp: DateTime(2026, 5, 3));
    final result = await UpdatePhaseData(repo)(current, next, today: today);
    expect((result.data as PregnancyData).basis, next.basis);
    expect(result.history.single.data, promil);
    expect(() => UpdatePhaseData(repo)(current, baby, today: today),
        throwsArgumentError);
  });

  test('UpdateAnalyticsConsent mencatat waktu tanpa mengubah consent utama',
      () async {
    final at = DateTime.utc(2026, 12, 25, 3);
    final result =
        await UpdateAnalyticsConsent(repo)(profile(promil), true, at: at);
    expect(result.consent.analytics, isTrue);
    expect(result.consent.analyticsChangedAt, at);
    expect(result.consent.acceptedAt, consent.acceptedAt);
    expect(result.data, promil);
  });

  group('suggestPhaseData', () {
    test('promil ke hamil memakai haid terakhir sebagai HPHT', () {
      final s = suggestPhaseData(
          profile(promil, [PhaseRecord(data: pregnancy, endedAt: today)]),
          Phase.hamil,
          today: today);
      expect(s.dueDateBasis, DueDateBasis.lastPeriod(promil.lastPeriodStart));
    });

    test('hamil ke melahirkan membawa HPHT, bukan data bayi lama', () {
      final s = suggestPhaseData(
          profile(pregnancy, [PhaseRecord(data: baby, endedAt: today)]),
          Phase.melahirkan,
          today: today);
      expect(s.pregnancyLmp, pregnancy.lmp);
      expect(s.baby, isNull);
    });

    test('haid lama tidak disarankan, panjang siklus tetap', () {
      final old =
          PromilData(lastPeriodStart: DateTime(2026, 1, 1), cycleLength: 30);
      final s = suggestPhaseData(
          profile(pregnancy, [PhaseRecord(data: old, endedAt: today)]),
          Phase.promil,
          today: today);
      expect(s.date, isNull);
      expect(s.cycleLength, 30);
    });
  });

  test('usia kehamilan saat lahir dihitung dari HPHT', () {
    final lmp = DateTime(2026, 5, 1);
    expect(gestationalAgeAtBirth(lmp, DateTime(2026, 12, 20)),
        const WeeksDays(33, 2));
    expect(gestationalAgeAtBirth(lmp, DateTime(2026, 6, 1)), isNull);
  });

  test('riwayat dan log consent tersimpan ke JSON', () {
    final p = OnboardingProfile.withData(
      consent: consent.withAnalytics(true, at: DateTime.utc(2026, 12, 25)),
      data: pregnancy,
      history: [
        PhaseRecord(data: promil, endedAt: today),
        PhaseRecord(data: baby, endedAt: today),
      ],
    );
    final loaded =
        OnboardingProfileModel.fromJson(OnboardingProfileModel.toJson(p));
    expect(loaded.history.map((r) => r.data), [promil, baby]);
    expect(loaded.history.first.endedAt, today);
    expect(loaded.consent.analyticsChangedAt, DateTime.utc(2026, 12, 25));
  });

  group('dasar perkiraan lahir', () {
    final scan =
        DueDateBasis.ultrasound(DateTime(2026, 7, 1), const WeeksDays(9, 2));

    test('USG dan tanggal dokter dihitung mundur ke HPHT', () {
      expect(scan.lmp, DateTime(2026, 4, 27));
      expect(scan.dueDate, DateTime(2027, 2, 1));
      expect(DueDateBasis.provider(DateTime(2026, 12, 6)).lmp,
          DateTime(2026, 3, 1));
    });

    test('catatan sejak HPHT paling awal tetap terhitung setelah koreksi', () {
      final later = DueDateBasis.provider(DateTime(2027, 2, 20));
      final revised = pregnancy.revise(later, at: today);
      expect(revised.lmp.isAfter(pregnancy.lmp), isTrue);
      expect(revised.earliestStart, pregnancy.lmp);
    });

    test('sumber dan riwayat tersimpan ke JSON', () {
      final revised = pregnancy
          .revise(scan, at: today)
          .revise(DueDateBasis.provider(DateTime(2027, 2, 3)), at: today);
      final loaded = OnboardingProfileModel.fromJson(
          OnboardingProfileModel.toJson(profile(revised)));
      expect(loaded.data, revised);
      expect((loaded.data as PregnancyData).changes, hasLength(2));
    });

    test('profil versi lama yang hanya berisi HPHT tetap terbaca', () {
      final json = OnboardingProfileModel.toJson(profile(pregnancy))
        ..['pregnancy'] = {'lmp': '2026-05-01'};
      final loaded = OnboardingProfileModel.fromJson(json);
      expect(loaded.data, pregnancy);
      expect(loaded.pregnancy!.basis.source, DueDateSource.lastPeriod);
    });

    test('kembali ke kehamilan yang sama membawa riwayatnya', () async {
      final revised = pregnancy.revise(scan, at: today);
      final result = await SwitchPhase(repo)(
          profile(baby, [PhaseRecord(data: revised, endedAt: today)]),
          PregnancyData.from(scan),
          today: today);
      expect(result.data, revised);
      expect(result.history.map((r) => r.data), [baby]);
    });
  });

  test('batas usia koreksi tepat di ulang tahun kedua', () {
    BabyData born(DateTime date, {bool? keep}) => BabyData(
        birthDate: date,
        gestationalWeeks: 32,
        weightGram: 1600,
        correctedAfterLimit: keep);
    final birth = DateTime(2024, 2, 29);
    expect(usesCorrectedAge(born(birth), DateTime(2026, 2, 27)), isTrue);
    expect(usesCorrectedAge(born(birth), DateTime(2026, 2, 28)), isFalse);
    expect(usesCorrectedAge(born(birth, keep: true), today), isTrue);
    expect(needsCorrectedAgeDecision(born(birth, keep: false), today), isFalse);
  });

  test('profil versi lama tanpa riwayat tetap terbaca', () {
    final json = OnboardingProfileModel.toJson(profile(promil))
      ..remove('history');
    (json['consent']! as Map).remove('analyticsChangedAt');
    final loaded = OnboardingProfileModel.fromJson(json);
    expect(loaded.history, isEmpty);
    expect(loaded.data, promil);
  });
}
