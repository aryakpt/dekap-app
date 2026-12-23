import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

abstract interface class OnboardingRepository {
  OnboardingProfile? getProfile();

  Future<void> saveProfile(OnboardingProfile profile);

  Future<void> clearProfile();
}
