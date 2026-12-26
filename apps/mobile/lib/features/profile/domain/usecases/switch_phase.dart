import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class SwitchPhase {
  const SwitchPhase(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current, PhaseData target,
      {required DateTime today}) async {
    if (target.phase == current.phase || target is RecoveryData) {
      throw ArgumentError('Fase tujuan tidak sah');
    }
    final next = _resume(current, target);
    final updated = OnboardingProfile.withData(
      consent: current.consent,
      data: next,
      history: [
        for (final r in current.history)
          if (r.isMemory || r.data != next) r,
        if (current.data is! RecoveryData)
          PhaseRecord(data: current.data, endedAt: today),
      ],
      undo: PhaseUndo.of(current, at: today),
    );
    await _repository.saveProfile(updated);
    return updated;
  }

  /// Kembali ke kehamilan yang sama tetap membawa riwayat perkiraan lahirnya.
  static PhaseData _resume(OnboardingProfile current, PhaseData target) {
    if (target is! PregnancyData) return target;
    for (final r in current.history.reversed) {
      if (r.data case final PregnancyData old
          when !r.isMemory && old.basis == target.basis) {
        return old;
      }
    }
    return target;
  }
}
