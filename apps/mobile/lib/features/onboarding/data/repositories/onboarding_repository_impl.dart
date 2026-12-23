import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._local);

  final OnboardingLocalDataSource _local;

  @override
  OnboardingProfile? getProfile() {
    final json = _local.read();
    return json == null ? null : OnboardingProfileModel.fromJson(json);
  }

  @override
  Future<void> saveProfile(OnboardingProfile profile) =>
      _local.write(OnboardingProfileModel.toJson(profile));

  @override
  Future<void> clearProfile() => _local.delete();
}
