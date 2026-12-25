import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/repositories/period_repository.dart';
import 'package:dekap/features/cycle/domain/validators/period_validators.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

/// Haid terakhir dari profil ikut dihitung bila belum ada di catatan.
List<Period> mergeWithProfile(List<Period> logged, DateTime profileStart) {
  final isNew = logged.isEmpty ||
      daysBetween(logged.last.start, profileStart) >= minDaysBetweenPeriods;
  return [...logged, if (isNew) Period(start: profileStart)];
}

class PeriodLog {
  const PeriodLog(this._periods, this._profiles);

  final PeriodRepository _periods;
  final OnboardingRepository _profiles;

  Future<OnboardingProfile> save(OnboardingProfile profile, Period period,
      {Period? replacing, required DateTime today}) async {
    final logged = _periods.getAll();
    final others = _merged(logged, profile)..remove(replacing);
    if (validatePeriodStart(period.start, others: others, today: today) !=
            null ||
        (period.end != null &&
            validatePeriodEnd(period.start, period.end,
                    others: others, today: today) !=
                null)) {
      throw ArgumentError('Catatan haid tidak valid');
    }
    return _commit(
      profile,
      [...others, period],
      () => _periods.apply(
        save: [
          for (final p in others)
            if (!logged.contains(p)) p,
          period,
        ],
        delete: [
          if (replacing != null && replacing.start != period.start)
            replacing.start,
        ],
      ),
    );
  }

  Future<OnboardingProfile> delete(
      OnboardingProfile profile, Period period) async {
    final remaining = _merged(_periods.getAll(), profile)..remove(period);
    if (remaining.isEmpty) {
      throw ArgumentError('Minimal satu catatan haid');
    }
    return _commit(
        profile, remaining, () => _periods.apply(delete: [period.start]));
  }

  Future<void> clear() => _periods.clear();

  List<Period> _merged(List<Period> logged, OnboardingProfile profile) =>
      mergeWithProfile(logged, profile.promil!.lastPeriodStart);

  /// Profil yang lebih baru dari catatan dianggap haid baru, jadi saat haid
  /// terakhir mundur, profil harus ditulis lebih dulu.
  Future<OnboardingProfile> _commit(OnboardingProfile profile,
      List<Period> result, Future<void> Function() writeLog) async {
    final current = profile.promil!;
    final latest =
        result.map((p) => p.start).reduce((a, b) => a.isAfter(b) ? a : b);
    if (latest == current.lastPeriodStart) {
      await writeLog();
      return profile;
    }
    final updated = OnboardingProfile.withData(
      consent: profile.consent,
      data:
          PromilData(lastPeriodStart: latest, cycleLength: current.cycleLength),
      history: profile.history,
    );
    final backwards = latest.isBefore(current.lastPeriodStart);
    if (backwards) await _profiles.saveProfile(updated);
    await writeLog();
    if (!backwards) await _profiles.saveProfile(updated);
    return updated;
  }
}
