import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class SwitchPhase {
  const SwitchPhase(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current, PhaseData target,
      {required DateTime today}) async {
    if (target.phase == current.phase) {
      throw ArgumentError('Fase tujuan sama dengan fase aktif');
    }
    final next = _resume(current, target);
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

  /// Kembali ke kehamilan yang sama tetap membawa riwayat perkiraan lahirnya.
  static PhaseData _resume(OnboardingProfile current, PhaseData target) {
    if (target is! PregnancyData) return target;
    for (final r in current.history.reversed) {
      if (r.data case final PregnancyData old when old.basis == target.basis) {
        return old;
      }
    }
    return target;
  }
}
