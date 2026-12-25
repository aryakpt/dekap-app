import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';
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
    final result = await UpdatePhaseData(repo)(current, next);
    expect(result.data, next);
    expect(result.history.single.data, promil);
    expect(() => UpdatePhaseData(repo)(current, baby), throwsArgumentError);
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
      expect(s.date, promil.lastPeriodStart);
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

  test('profil versi lama tanpa riwayat tetap terbaca', () {
    final json = OnboardingProfileModel.toJson(profile(promil))
      ..remove('history');
    (json['consent']! as Map).remove('analyticsChangedAt');
    final loaded = OnboardingProfileModel.fromJson(json);
    expect(loaded.history, isEmpty);
    expect(loaded.data, promil);
  });
}
