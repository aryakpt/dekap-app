import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('profil tersimpan dan terbaca kembali', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = OnboardingRepositoryImpl(
        OnboardingLocalDataSource(await SharedPreferences.getInstance()));
    expect(repo.getProfile(), isNull);

    await repo.saveProfile(
      OnboardingProfile(
        consent: Consent(
            acceptedAt: DateTime.utc(2026, 12, 23, 1), analytics: false),
        phase: Phase.melahirkan,
        baby: BabyData(
          birthDate: DateTime(2026, 10, 1),
          gestationalWeeks: 30,
          gestationalDays: 2,
          weightGram: 1350,
          lengthCm: 39.5,
          babyCount: 2,
        ),
      ),
    );

    final loaded = repo.getProfile()!;
    expect(loaded.phase, Phase.melahirkan);
    expect(loaded.consent.analytics, isFalse);
    expect(loaded.consent.policyVersion, Consent.currentPolicyVersion);
    expect(loaded.baby!.birthDate, DateTime(2026, 10, 1));
    expect(loaded.baby!.gestationalWeeks, 30);
    expect(loaded.baby!.lengthCm, 39.5);
    expect(loaded.baby!.headCircumferenceCm, isNull);
    expect(loaded.baby!.isPremature, isTrue);
    expect(loaded.baby!.babyCount, 2);

    await repo.clearProfile();
    expect(repo.getProfile(), isNull);
  });
}
