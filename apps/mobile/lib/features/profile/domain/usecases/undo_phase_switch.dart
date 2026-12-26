import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class UndoPhaseSwitch {
  const UndoPhaseSwitch(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current,
      {required DateTime today}) async {
    final undo = current.undo;
    if (undo == null || !undo.isAvailable(today)) {
      throw StateError('Pergantian fase tidak bisa dibatalkan');
    }
    final updated = OnboardingProfile.withData(
        consent: current.consent, data: undo.data, history: undo.history);
    await _repository.saveProfile(updated);
    return updated;
  }
}
