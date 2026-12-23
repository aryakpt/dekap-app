import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:dekap/features/onboarding/domain/usecases/complete_onboarding.dart';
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
  late _FakeRepository repo;
  late CompleteOnboarding complete;
  final consent =
      Consent(acceptedAt: DateTime.utc(2026, 12, 23), analytics: false);

  setUp(() {
    repo = _FakeRepository();
    complete = CompleteOnboarding(repo);
  });

  test('menolak bila consent belum ada', () {
    expect(
      () => complete(
          consent: null,
          phase: Phase.hamil,
          pregnancy: PregnancyData(lmp: DateTime(2026, 10, 1))),
      throwsA(isA<IncompleteOnboardingException>()),
    );
    expect(repo.saved, isNull);
  });

  test('menolak bila data fase terpilih belum diisi', () {
    expect(() => complete(consent: consent, phase: Phase.hamil),
        throwsA(isA<IncompleteOnboardingException>()));
  });

  test('hanya menyimpan data milik fase terpilih', () async {
    final profile = await complete(
      consent: consent,
      phase: Phase.hamil,
      pregnancy: PregnancyData(lmp: DateTime(2026, 10, 1)),
      promil:
          PromilData(lastPeriodStart: DateTime(2026, 9, 1), cycleLength: 28),
    );
    expect(profile.promil, isNull);
    expect(repo.saved!.pregnancy!.dueDate, DateTime(2027, 7, 8));
  });
}
