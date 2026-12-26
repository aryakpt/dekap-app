import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class UpdatePhaseData {
  const UpdatePhaseData(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current, PhaseData data,
      {required DateTime today}) async {
    if (data.phase != current.phase) {
      throw ArgumentError('Data bukan milik fase aktif');
    }
    final updated = OnboardingProfile.withData(
        consent: current.consent,
        data: data is PregnancyData
            ? current.pregnancy!.revise(data.basis, at: today)
            : data,
        history: current.history);
    await _repository.saveProfile(updated);
    return updated;
  }
}
