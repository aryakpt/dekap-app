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

enum NicuStatus { inCare, home }

class Baby {
  const Baby(
      {required this.number,
      this.name = '',
      this.weightGram,
      this.lengthCm,
      this.headCircumferenceCm,
      this.nicu});

  static const maxNameLength = 30;

  /// Tetap sama walau saudaranya tidak aktif lagi, karena catatan harian
  /// memakai nomor ini.
  final int number;
  final String name;
  final int? weightGram;
  final double? lengthCm;
  final double? headCircumferenceCm;

  /// Null berarti belum pernah ditanyakan.
  final NicuStatus? nicu;

  bool get inNicu => nicu == NicuStatus.inCare;

  String get label => name.isEmpty ? 'Bayi $number' : name;

  Baby withNicu(NicuStatus? value) => Baby(
      number: number,
      name: name,
      weightGram: weightGram,
      lengthCm: lengthCm,
      headCircumferenceCm: headCircumferenceCm,
      nicu: value);

  @override
  bool operator ==(Object other) =>
      other is Baby &&
      other.number == number &&
      other.name == name &&
      other.weightGram == weightGram &&
      other.lengthCm == lengthCm &&
      other.headCircumferenceCm == headCircumferenceCm &&
      other.nicu == nicu;

  @override
  int get hashCode => Object.hash(
      number, name, weightGram, lengthCm, headCircumferenceCm, nicu);
}

String babyNames(Iterable<Baby> babies) {
  final names = [for (final b in babies) b.label];
  return switch (names.length) {
    < 2 => names.join(),
    2 => names.join(' dan '),
    _ => '${names.take(names.length - 1).join(', ')}, dan ${names.last}',
  };
}

class BabyData extends PhaseData {
  BabyData({
    required DateTime birthDate,
    required int weightGram,
    int? gestationalWeeks,
    int gestationalDays = 0,
    double? lengthCm,
    double? headCircumferenceCm,
    int babyCount = 1,
    bool? correctedAfterLimit,
    DateTime? nursingEndedAt,
  }) : this.of(
          birthDate: birthDate,
          gestationalWeeks: gestationalWeeks,
          gestationalDays: gestationalDays,
          babies: [
            Baby(
                number: 1,
                weightGram: weightGram,
                lengthCm: lengthCm,
                headCircumferenceCm: headCircumferenceCm),
            for (var i = 2; i <= babyCount; i++) Baby(number: i),
          ],
          correctedAfterLimit: correctedAfterLimit,
          nursingEndedAt: nursingEndedAt,
        );

  const BabyData.of({
    required this.birthDate,
    required this.babies,
    this.gestationalWeeks,
    this.gestationalDays = 0,
    this.correctedAfterLimit,
    this.nursingEndedAt,
  });

  final DateTime birthDate;
  final List<Baby> babies;
  final int? gestationalWeeks;
  final int gestationalDays;

  /// Pilihan orang tua setelah usia 24 bulan; null berarti belum memilih.
  final bool? correctedAfterLimit;

  final DateTime? nursingEndedAt;

  int get babyCount => babies.length;

  List<Baby> get nicuBabies => [
        for (final b in babies)
          if (b.inNicu) b
      ];

  bool get allInNicu => babies.every((b) => b.inNicu);

  Baby? babyOf(int number) {
    for (final b in babies) {
      if (b.number == number) return b;
    }
    return null;
  }

  BabyData withBabies(List<Baby> babies) => _copy(
      babies: babies,
      correctedAfterLimit: correctedAfterLimit,
      nursingEndedAt: nursingEndedAt);

  BabyData withCorrectedAfterLimit(bool? value) => _copy(
      babies: babies,
      correctedAfterLimit: value,
      nursingEndedAt: nursingEndedAt);

  BabyData withNursingEndedAt(DateTime? value) => _copy(
      babies: babies,
      correctedAfterLimit: correctedAfterLimit,
      nursingEndedAt: value);

  BabyData _copy(
          {required List<Baby> babies,
          required bool? correctedAfterLimit,
          required DateTime? nursingEndedAt}) =>
      BabyData.of(
        birthDate: birthDate,
        babies: babies,
        gestationalWeeks: gestationalWeeks,
        gestationalDays: gestationalDays,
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
      other.correctedAfterLimit == correctedAfterLimit &&
      other.nursingEndedAt == nursingEndedAt &&
      other.babies.length == babies.length &&
      babies.indexed.every((b) => other.babies[b.$1] == b.$2);

  @override
  int get hashCode => Object.hash(birthDate, gestationalWeeks, gestationalDays,
      correctedAfterLimit, nursingEndedAt, Object.hashAll(babies));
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
  const Loss(
      {required this.closedAt,
      this.date,
      this.note = '',
      this.siblingsRemain = false});

  /// Saat pengguna menutup fase; juga penanda satu Kenangan.
  final DateTime closedAt;
  final DateTime? date;
  final String note;

  /// Hanya sebagian bayi kembar yang ditutup; fasenya tetap berjalan.
  final bool siblingsRemain;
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
