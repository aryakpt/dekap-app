import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class SwitchPhase {
  const SwitchPhase(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current, PhaseData next,
      {required DateTime today}) async {
    if (next.phase == current.phase) {
      throw ArgumentError('Fase tujuan sama dengan fase aktif');
    }
    final updated = OnboardingProfile.withData(
      consent: current.consent,
      data: next,
      history: [
        for (final r in current.history)
          if (r.data != next) r,
        PhaseRecord(data: current.data, endedAt: today),
      ],
    );
    await _repository.saveProfile(updated);
    return updated;
  }
}
