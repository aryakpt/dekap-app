import 'package:dekap/core/clinical/clinical_dates.dart';

enum Phase {
  promil('Program hamil'),
  hamil('Hamil'),
  melahirkan('Sudah melahirkan'),
  pemulihan('Pemulihan');

  const Phase(this.label);
  final String label;

  /// Pemulihan hanya dimulai lewat alur kehilangan, tidak dipilih langsung.
  static const selectable = [promil, hamil, melahirkan];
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
    this.nursingEndedAt,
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

  final DateTime? nursingEndedAt;

  BabyData withCorrectedAfterLimit(bool? value) =>
      _copy(correctedAfterLimit: value, nursingEndedAt: nursingEndedAt);

  BabyData withNursingEndedAt(DateTime? value) =>
      _copy(correctedAfterLimit: correctedAfterLimit, nursingEndedAt: value);

  BabyData _copy(
          {required bool? correctedAfterLimit,
          required DateTime? nursingEndedAt}) =>
      BabyData(
        birthDate: birthDate,
        gestationalWeeks: gestationalWeeks,
        gestationalDays: gestationalDays,
        weightGram: weightGram,
        lengthCm: lengthCm,
        headCircumferenceCm: headCircumferenceCm,
        babyCount: babyCount,
        correctedAfterLimit: correctedAfterLimit,
        nursingEndedAt: nursingEndedAt,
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
      other.correctedAfterLimit == correctedAfterLimit &&
      other.nursingEndedAt == nursingEndedAt;

  @override
  int get hashCode => Object.hash(
      birthDate,
      gestationalWeeks,
      gestationalDays,
      weightGram,
      lengthCm,
      headCircumferenceCm,
      babyCount,
      correctedAfterLimit,
      nursingEndedAt);
}

class RecoveryData extends PhaseData {
  const RecoveryData({required this.startedAt, required this.bodyCare});

  final DateTime startedAt;

  /// Tubuh ibu juga sedang pulih, jadi tanda bahaya perlu ditampilkan.
  final bool bodyCare;

  @override
  Phase get phase => Phase.pemulihan;

  @override
  bool operator ==(Object other) =>
      other is RecoveryData &&
      other.startedAt == startedAt &&
      other.bodyCare == bodyCare;

  @override
  int get hashCode => Object.hash(startedAt, bodyCare);
}

class Loss {
  const Loss({required this.closedAt, this.date, this.note = ''});

  /// Saat pengguna menutup fase; juga penanda satu Kenangan.
  final DateTime closedAt;
  final DateTime? date;
  final String note;
}

class PhaseRecord {
  const PhaseRecord({required this.data, required this.endedAt, this.loss});

  final PhaseData data;
  final DateTime endedAt;
  final Loss? loss;

  bool get isMemory => loss != null;
}

class PhaseUndo {
  const PhaseUndo(
      {required this.at, required this.data, required this.history});

  factory PhaseUndo.of(OnboardingProfile profile, {required DateTime at}) =>
      PhaseUndo(at: at, data: profile.data, history: profile.history);

  static const days = 7;

  final DateTime at;
  final PhaseData data;
  final List<PhaseRecord> history;

  DateTime get lastDay => addDays(at, days);

  bool isAvailable(DateTime today) => !today.isAfter(lastDay);
}

class OnboardingProfile {
  const OnboardingProfile(
      {required this.consent,
      required this.phase,
      this.promil,
      this.pregnancy,
      this.baby,
      this.recovery,
      this.history = const [],
      this.undo});

  factory OnboardingProfile.withData({
    required Consent consent,
    required PhaseData data,
    List<PhaseRecord> history = const [],
    PhaseUndo? undo,
  }) =>
      OnboardingProfile(
        consent: consent,
        phase: data.phase,
        promil: data is PromilData ? data : null,
        pregnancy: data is PregnancyData ? data : null,
        baby: data is BabyData ? data : null,
        recovery: data is RecoveryData ? data : null,
        history: history,
        undo: undo,
      );

  final Consent consent;
  final Phase phase;
  final PromilData? promil;
  final PregnancyData? pregnancy;
  final BabyData? baby;
  final RecoveryData? recovery;
  final List<PhaseRecord> history;
  final PhaseUndo? undo;

  Iterable<PhaseRecord> get memories => history.where((r) => r.isMemory);

  OnboardingProfile withCurrentData(PhaseData data) =>
      OnboardingProfile.withData(
          consent: consent, data: data, history: history, undo: undo);

  PhaseData get data => switch (phase) {
        Phase.promil => promil!,
        Phase.hamil => pregnancy!,
        Phase.melahirkan => baby!,
        Phase.pemulihan => recovery!,
      };

  PhaseData? lastDataOf(Phase phase) {
    for (final record in history.reversed) {
      if (record.data.phase == phase && !record.isMemory) return record.data;
    }
    return null;
  }
}
