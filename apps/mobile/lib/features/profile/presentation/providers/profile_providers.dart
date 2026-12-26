import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/profile/domain/usecases/switch_phase.dart';
import 'package:dekap/features/profile/domain/usecases/update_analytics_consent.dart';
import 'package:dekap/features/profile/domain/usecases/update_phase_data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final updatePhaseDataProvider =
    Provider((ref) => UpdatePhaseData(ref.watch(onboardingRepositoryProvider)));
final switchPhaseProvider =
    Provider((ref) => SwitchPhase(ref.watch(onboardingRepositoryProvider)));
final updateAnalyticsConsentProvider = Provider(
    (ref) => UpdateAnalyticsConsent(ref.watch(onboardingRepositoryProvider)));

final profileActionsProvider = Provider(ProfileActions.new);

class ProfileActions {
  const ProfileActions(this._ref);

  final Ref _ref;

  OnboardingProfile get _current => _ref.read(savedProfileProvider)!;

  void _publish(OnboardingProfile profile) =>
      _ref.read(savedProfileProvider.notifier).set(profile);

  Future<void> updateData(PhaseData data) async =>
      _publish(await _ref.read(updatePhaseDataProvider)(_current, data,
          today: _ref.read(todayProvider)));

  Future<void> keepCorrectedAge(bool keep) =>
      updateData(_current.baby!.withCorrectedAfterLimit(keep));

  Future<void> switchTo(PhaseData data) async =>
      _publish(await _ref.read(switchPhaseProvider)(_current, data,
          today: _ref.read(todayProvider)));

  Future<void> setAnalytics(bool allowed) async => _publish(
      await _ref.read(updateAnalyticsConsentProvider)(_current, allowed,
          at: DateTime.now().toUtc()));
}
