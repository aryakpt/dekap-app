import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:dekap/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:dekap/features/onboarding/domain/usecases/complete_onboarding.dart';
import 'package:dekap/features/onboarding/domain/usecases/get_onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/usecases/reset_onboarding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepositoryImpl(
      OnboardingLocalDataSource(ref.watch(sharedPreferencesProvider))),
);

final getOnboardingProfileProvider = Provider(
    (ref) => GetOnboardingProfile(ref.watch(onboardingRepositoryProvider)));
final completeOnboardingProvider = Provider(
    (ref) => CompleteOnboarding(ref.watch(onboardingRepositoryProvider)));
final resetOnboardingProvider =
    Provider((ref) => ResetOnboarding(ref.watch(onboardingRepositoryProvider)));

final savedProfileProvider =
    NotifierProvider<SavedProfileNotifier, OnboardingProfile?>(
        SavedProfileNotifier.new);

class SavedProfileNotifier extends Notifier<OnboardingProfile?> {
  @override
  OnboardingProfile? build() => ref.watch(getOnboardingProfileProvider)();

  void set(OnboardingProfile profile) => state = profile;

  Future<void> reset() async {
    await ref.read(resetOnboardingProvider)();
    state = null;
  }
}

class OnboardingDraft {
  const OnboardingDraft(
      {this.consent, this.phase, this.promil, this.pregnancy, this.baby});

  final Consent? consent;
  final Phase? phase;
  final PromilData? promil;
  final PregnancyData? pregnancy;
  final BabyData? baby;
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftNotifier, OnboardingDraft>(
        OnboardingDraftNotifier.new);

class OnboardingDraftNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void acceptConsent({required bool analytics}) => state = OnboardingDraft(
        consent:
            Consent(acceptedAt: DateTime.now().toUtc(), analytics: analytics),
        phase: state.phase,
      );

  void selectPhase(Phase phase) =>
      state = OnboardingDraft(consent: state.consent, phase: phase);

  void setPromil(PromilData data) => state = OnboardingDraft(
      consent: state.consent, phase: Phase.promil, promil: data);

  void setPregnancy(PregnancyData data) => state = OnboardingDraft(
      consent: state.consent, phase: Phase.hamil, pregnancy: data);

  void setBaby(BabyData data) => state = OnboardingDraft(
      consent: state.consent, phase: Phase.melahirkan, baby: data);

  Future<void> complete() async {
    final d = state;
    final profile = await ref.read(completeOnboardingProvider)(
      consent: d.consent,
      phase: d.phase,
      promil: d.promil,
      pregnancy: d.pregnancy,
      baby: d.baby,
    );
    ref.read(savedProfileProvider.notifier).set(profile);
    state = const OnboardingDraft();
  }
}
