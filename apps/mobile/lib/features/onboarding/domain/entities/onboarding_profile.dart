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
      this.analyticsChangedAt,
      this.policyVersion = currentPolicyVersion});

  static const currentPolicyVersion = '2026-12-draft';

  final DateTime acceptedAt;
  final bool analytics;
  final DateTime? analyticsChangedAt;
  final String policyVersion;

  Consent withAnalytics(bool value, {required DateTime at}) => Consent(
        acceptedAt: acceptedAt,
        analytics: value,
        analyticsChangedAt: at,
        policyVersion: policyVersion,
      );
}

sealed class PhaseData {
  const PhaseData();

  Phase get phase;
}

class PromilData extends PhaseData {
  const PromilData({required this.lastPeriodStart, required this.cycleLength});

  final DateTime lastPeriodStart;
  final int cycleLength;

  @override
  Phase get phase => Phase.promil;

  @override
  bool operator ==(Object other) =>
      other is PromilData &&
      other.lastPeriodStart == lastPeriodStart &&
      other.cycleLength == cycleLength;

  @override
  int get hashCode => Object.hash(lastPeriodStart, cycleLength);
}

class PregnancyData extends PhaseData {
  const PregnancyData({required this.lmp});

  final DateTime lmp;

  DateTime get dueDate => dueDateFromLmp(lmp);

  @override
  Phase get phase => Phase.hamil;

  @override
  bool operator ==(Object other) => other is PregnancyData && other.lmp == lmp;

  @override
  int get hashCode => lmp.hashCode;
}

class BabyData extends PhaseData {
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

  @override
  Phase get phase => Phase.melahirkan;

  @override
  bool operator ==(Object other) =>
      other is BabyData &&
      other.birthDate == birthDate &&
      other.gestationalWeeks == gestationalWeeks &&
      other.gestationalDays == gestationalDays &&
      other.weightGram == weightGram &&
      other.lengthCm == lengthCm &&
      other.headCircumferenceCm == headCircumferenceCm &&
      other.babyCount == babyCount;

  @override
  int get hashCode => Object.hash(birthDate, gestationalWeeks, gestationalDays,
      weightGram, lengthCm, headCircumferenceCm, babyCount);
}

class PhaseRecord {
  const PhaseRecord({required this.data, required this.endedAt});

  final PhaseData data;
  final DateTime endedAt;
}

class OnboardingProfile {
  const OnboardingProfile(
      {required this.consent,
      required this.phase,
      this.promil,
      this.pregnancy,
      this.baby,
      this.history = const []});

  factory OnboardingProfile.withData({
    required Consent consent,
    required PhaseData data,
    List<PhaseRecord> history = const [],
  }) =>
      OnboardingProfile(
        consent: consent,
        phase: data.phase,
        promil: data is PromilData ? data : null,
        pregnancy: data is PregnancyData ? data : null,
        baby: data is BabyData ? data : null,
        history: history,
      );

  final Consent consent;
  final Phase phase;
  final PromilData? promil;
  final PregnancyData? pregnancy;
  final BabyData? baby;
  final List<PhaseRecord> history;

  PhaseData get data => switch (phase) {
        Phase.promil => promil!,
        Phase.hamil => pregnancy!,
        Phase.melahirkan => baby!,
      };

  PhaseData? lastDataOf(Phase phase) {
    for (final record in history.reversed) {
      if (record.data.phase == phase) return record.data;
    }
    return null;
  }
}
