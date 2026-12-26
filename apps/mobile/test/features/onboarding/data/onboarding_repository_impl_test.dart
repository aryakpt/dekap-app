import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/in_memory_document_store.dart';

void main() {
  test('profil tersimpan dan terbaca kembali', () async {
    final repo = OnboardingRepositoryImpl(
        OnboardingLocalDataSource(InMemoryDocumentStore()));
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
    expect(loaded.baby!.babies.first.lengthCm, 39.5);
    expect(loaded.baby!.babies.first.headCircumferenceCm, isNull);
    expect(loaded.baby!.isPremature, isTrue);
    expect(loaded.baby!.babyCount, 2);

    await repo.clearProfile();
    expect(repo.getProfile(), isNull);
  });

  test('profil kembar versi lama tetap terbaca', () {
    final loaded = OnboardingProfileModel.fromJson({
      'consent': {
        'acceptedAt': '2026-12-23T01:00:00.000Z',
        'analytics': false,
        'policyVersion': Consent.currentPolicyVersion,
      },
      'phase': 'melahirkan',
      'baby': {
        'birthDate': '2026-10-01',
        'gestationalWeeks': 30,
        'gestationalDays': 2,
        'weightGram': 1350,
        'lengthCm': 39.5,
        'headCircumferenceCm': null,
        'babyCount': 2,
      },
    });
    expect(loaded.baby!.babies, const [
      Baby(number: 1, weightGram: 1350, lengthCm: 39.5),
      Baby(number: 2),
    ]);
  });
}
