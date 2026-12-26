import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/validators/onboarding_validators.dart';

class PhaseSuggestion {
  const PhaseSuggestion({
    this.date,
    this.cycleLength,
    this.baby,
    this.pregnancyLmp,
    this.dueDateBasis,
  });

  final DateTime? date;
  final int? cycleLength;
  final BabyData? baby;
  final DateTime? pregnancyLmp;
  final DueDateBasis? dueDateBasis;
}

PhaseSuggestion suggestPhaseData(OnboardingProfile current, Phase target,
    {required DateTime today}) {
  switch (target) {
    case Phase.promil:
      final last = current.lastDataOf(Phase.promil) as PromilData?;
      if (last == null) return const PhaseSuggestion();
      final recent = current.phase != Phase.pemulihan &&
          daysBetween(last.lastPeriodStart, today) <= maxCycleLength;
      return PhaseSuggestion(
        date: recent ? last.lastPeriodStart : null,
        cycleLength: last.cycleLength,
      );
    case Phase.hamil:
      final basis = switch (current.promil?.lastPeriodStart) {
        final lmp? => DueDateBasis.lastPeriod(lmp),
        null => (current.lastDataOf(Phase.hamil) as PregnancyData?)?.basis,
      };
      return PhaseSuggestion(
          dueDateBasis:
              validateLmp(basis?.lmp, today: today) == null ? basis : null);
    case Phase.melahirkan:
      if (current.pregnancy case final pregnancy?) {
        return PhaseSuggestion(pregnancyLmp: pregnancy.lmp);
      }
      return PhaseSuggestion(
          baby: current.lastDataOf(Phase.melahirkan) as BabyData?);
    case Phase.pemulihan:
      return const PhaseSuggestion();
  }
}

WeeksDays? gestationalAgeAtBirth(DateTime lmp, DateTime birthDate) {
  final days = daysBetween(lmp, birthDate);
  if (days < minGestationalWeeks * 7) return null;
  final age = WeeksDays.fromDays(days);
  return age.weeks > maxGestationalWeeks ? null : age;
}
