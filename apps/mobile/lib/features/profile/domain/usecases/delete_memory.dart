import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class DeleteMemory {
  const DeleteMemory(this._repository);

  final OnboardingRepository _repository;

  /// Salinan untuk pembatalan ikut dibuang karena masih memuat data ini.
  Future<OnboardingProfile> call(OnboardingProfile current, Loss memory) async {
    final updated = OnboardingProfile.withData(
      consent: current.consent,
      data: current.data,
      history: [
        for (final r in current.history)
          if (r.loss?.closedAt != memory.closedAt) r,
      ],
    );
    await _repository.saveProfile(updated);
    return updated;
  }
}
