import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/cycle/data/repositories/period_repository_impl.dart';
import 'package:dekap/features/cycle/domain/entities/cycle_forecast.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/repositories/period_repository.dart';
import 'package:dekap/features/cycle/domain/usecases/period_log.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final periodRepositoryProvider = Provider<PeriodRepository>(
    (ref) => PeriodRepositoryImpl(ref.watch(periodStoreProvider)));

final periodLogProvider = Provider((ref) => PeriodLog(
    ref.watch(periodRepositoryProvider),
    ref.watch(onboardingRepositoryProvider)));

final loggedPeriodsProvider =
    NotifierProvider<LoggedPeriodsNotifier, List<Period>>(
        LoggedPeriodsNotifier.new);

class LoggedPeriodsNotifier extends Notifier<List<Period>> {
  @override
  List<Period> build() => ref.watch(periodRepositoryProvider).getAll();

  OnboardingProfile get _profile => ref.read(savedProfileProvider)!;

  Future<void> save(Period period, {Period? replacing}) =>
      _publish(() => ref.read(periodLogProvider).save(_profile, period,
          replacing: replacing, today: ref.read(todayProvider)));

  Future<void> delete(Period period) =>
      _publish(() => ref.read(periodLogProvider).delete(_profile, period));

  Future<void> clear() async {
    await ref.read(periodLogProvider).clear();
    state = const [];
  }

  Future<void> _publish(Future<OnboardingProfile> Function() action) async {
    final profile = await action();
    ref.read(savedProfileProvider.notifier).set(profile);
    state = ref.read(periodRepositoryProvider).getAll();
  }
}

final cycleForecastProvider = Provider<CycleForecast?>((ref) {
  final data = ref.watch(savedProfileProvider)?.promil;
  if (data == null) return null;
  return CycleForecast.from(
    mergeWithProfile(ref.watch(loggedPeriodsProvider), data.lastPeriodStart),
    fallbackLength: data.cycleLength,
    today: ref.watch(todayProvider),
  );
});
