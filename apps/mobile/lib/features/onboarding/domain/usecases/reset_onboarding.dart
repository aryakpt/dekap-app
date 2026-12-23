import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class ResetOnboarding {
  const ResetOnboarding(this._repository);

  final OnboardingRepository _repository;

  Future<void> call() => _repository.clearProfile();
}
