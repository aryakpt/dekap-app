import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class CompleteOnboarding {
  const CompleteOnboarding(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call({
    required Consent? consent,
    required Phase? phase,
    PromilData? promil,
    PregnancyData? pregnancy,
    BabyData? baby,
  }) async {
    if (consent == null) {
      throw const IncompleteOnboardingException('Consent belum disetujui');
    }
    final dataMissing = switch (phase) {
      null || Phase.pemulihan => true,
      Phase.promil => promil == null,
      Phase.hamil => pregnancy == null,
      Phase.melahirkan => baby == null,
    };
    if (dataMissing) {
      throw const IncompleteOnboardingException('Data fase belum lengkap');
    }

    final profile = OnboardingProfile(
      consent: consent,
      phase: phase!,
      promil: phase == Phase.promil ? promil : null,
      pregnancy: phase == Phase.hamil ? pregnancy : null,
      baby: phase == Phase.melahirkan ? baby : null,
    );
    await _repository.saveProfile(profile);
    return profile;
  }
}

class IncompleteOnboardingException implements Exception {
  const IncompleteOnboardingException(this.message);

  final String message;

  @override
  String toString() => 'IncompleteOnboardingException: $message';
}
