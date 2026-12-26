import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class UpdateAnalyticsConsent {
  const UpdateAnalyticsConsent(this._repository);

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current, bool allowed,
      {required DateTime at}) async {
    final updated = OnboardingProfile.withData(
      consent: current.consent.withAnalytics(allowed, at: at),
      data: current.data,
      history: current.history,
      undo: current.undo,
    );
    await _repository.saveProfile(updated);
    return updated;
  }
}
