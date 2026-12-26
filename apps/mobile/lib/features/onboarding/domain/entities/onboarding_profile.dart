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

enum DueDateSource { lastPeriod, ultrasound, provider }

class DueDateBasis {
  const DueDateBasis._(this.source, this.dueDate,
      {this.scanDate, this.scanAge});

  factory DueDateBasis.lastPeriod(DateTime lmp) =>
      DueDateBasis._(DueDateSource.lastPeriod, dueDateFromLmp(lmp));

  factory DueDateBasis.ultrasound(DateTime scanDate, WeeksDays age) =>
      DueDateBasis._(DueDateSource.ultrasound,
          addDays(scanDate, pregnancyDays - age.totalDays),
          scanDate: scanDate, scanAge: age);

  factory DueDateBasis.provider(DateTime dueDate) =>
      DueDateBasis._(DueDateSource.provider, dueDate);

  final DueDateSource source;
  final DateTime dueDate;
  final DateTime? scanDate;
  final WeeksDays? scanAge;

  DateTime get lmp => lmpFromDueDate(dueDate);

  @override
  bool operator ==(Object other) =>
      other is DueDateBasis &&
      other.source == source &&
      other.dueDate == dueDate &&
      other.scanDate == scanDate &&
      other.scanAge == scanAge;

  @override
  int get hashCode => Object.hash(source, dueDate, scanDate, scanAge);
}

class DueDateChange {
  const DueDateChange({required this.previous, required this.changedAt});

  final DueDateBasis previous;
  final DateTime changedAt;

  @override
  bool operator ==(Object other) =>
      other is DueDateChange &&
      other.previous == previous &&
      other.changedAt == changedAt;

  @override
  int get hashCode => Object.hash(previous, changedAt);
}

class PregnancyData extends PhaseData {
  PregnancyData({required DateTime lmp})
      : basis = DueDateBasis.lastPeriod(lmp),
        changes = const [];

  const PregnancyData.from(this.basis, {this.changes = const []});

  final DueDateBasis basis;
  final List<DueDateChange> changes;

  /// Dihitung mundur dari perkiraan lahir bila sumbernya bukan haid terakhir.
  DateTime get lmp => basis.lmp;
  DateTime get dueDate => basis.dueDate;

  /// Awal paling dini yang pernah dipakai, supaya koreksi tidak
  /// menyembunyikan catatan lama.
  DateTime get earliestStart => changes
      .map((c) => c.previous.lmp)
      .fold(lmp, (a, b) => b.isBefore(a) ? b : a);

  PregnancyData revise(DueDateBasis next, {required DateTime at}) =>
      next == basis
          ? this
          : PregnancyData.from(next, changes: [
              ...changes,
              DueDateChange(previous: basis, changedAt: at),
            ]);

  @override
  Phase get phase => Phase.hamil;

  @override
  bool operator ==(Object other) =>
      other is PregnancyData &&
      other.basis == basis &&
      other.changes.length == changes.length &&
      changes.indexed.every((c) => other.changes[c.$1] == c.$2);

  @override
  int get hashCode => Object.hash(basis, Object.hashAll(changes));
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
    this.correctedAfterLimit,
  });

  final DateTime birthDate;
  final int? gestationalWeeks;
  final int gestationalDays;
  final int weightGram;
  final double? lengthCm;
  final double? headCircumferenceCm;
  final int babyCount;

  /// Pilihan orang tua setelah usia 24 bulan; null berarti belum memilih.
  final bool? correctedAfterLimit;

  BabyData withCorrectedAfterLimit(bool? value) => BabyData(
        birthDate: birthDate,
        gestationalWeeks: gestationalWeeks,
        gestationalDays: gestationalDays,
        weightGram: weightGram,
        lengthCm: lengthCm,
        headCircumferenceCm: headCircumferenceCm,
        babyCount: babyCount,
        correctedAfterLimit: value,
      );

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
      other.babyCount == babyCount &&
      other.correctedAfterLimit == correctedAfterLimit;

  @override
  int get hashCode => Object.hash(
      birthDate,
      gestationalWeeks,
      gestationalDays,
      weightGram,
      lengthCm,
      headCircumferenceCm,
      babyCount,
      correctedAfterLimit);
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
