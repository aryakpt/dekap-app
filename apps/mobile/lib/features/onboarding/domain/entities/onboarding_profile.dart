import 'package:dekap/core/clinical/clinical_dates.dart';

enum Phase {
  promil('Program hamil'),
  hamil('Hamil'),
  melahirkan('Sudah melahirkan');

  const Phase(this.label);
  final String label;
}

class Consent {
  const Consent(
      {required this.acceptedAt,
      required this.analytics,
      this.policyVersion = currentPolicyVersion});

  static const currentPolicyVersion = '2026-12-draft';

  final DateTime acceptedAt;
  final bool analytics;
  final String policyVersion;
}

class PromilData {
  const PromilData({required this.lastPeriodStart, required this.cycleLength});

  final DateTime lastPeriodStart;
  final int cycleLength;
}

class PregnancyData {
  const PregnancyData({required this.lmp});

  final DateTime lmp;

  DateTime get dueDate => dueDateFromLmp(lmp);
}

class BabyData {
  const BabyData({
    required this.birthDate,
    required this.weightGram,
    this.gestationalWeeks,
    this.gestationalDays = 0,
    this.lengthCm,
    this.headCircumferenceCm,
    this.babyCount = 1,
  });

  final DateTime birthDate;
  final int? gestationalWeeks;
  final int gestationalDays;
  final int weightGram;
  final double? lengthCm;
  final double? headCircumferenceCm;
  final int babyCount;

  bool get isPremature =>
      gestationalWeeks != null && gestationalWeeks! < prematureBeforeWeeks;
}

class OnboardingProfile {
  const OnboardingProfile(
      {required this.consent,
      required this.phase,
      this.promil,
      this.pregnancy,
      this.baby});

  final Consent consent;
  final Phase phase;
  final PromilData? promil;
  final PregnancyData? pregnancy;
  final BabyData? baby;
}
