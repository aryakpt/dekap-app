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
        consent: current.consent,
        data: _restored(current.data, undo.data),
        history: undo.history);
    await _repository.saveProfile(updated);
    return updated;
  }

  /// Fase yang sama berarti hanya sebagian bayi yang ditutup, jadi perubahan
  /// data saudaranya sejak itu dipertahankan.
  static PhaseData _restored(PhaseData now, PhaseData before) =>
      now is BabyData && before is BabyData
          ? now.withBabies([
              for (final b in before.babies) now.babyOf(b.number) ?? b,
              for (final b in now.babies)
                if (before.babyOf(b.number) == null) b,
            ])
          : before;
}
