import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class GetOnboardingProfile {
  const GetOnboardingProfile(this._repository);

  final OnboardingRepository _repository;

  OnboardingProfile? call() => _repository.getProfile();
}
