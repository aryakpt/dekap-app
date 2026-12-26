import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

enum LogKind {
  kick('Gerakan janin', {Phase.hamil}),
  contraction('Kontraksi', {Phase.hamil}),
  supplement('Vitamin & suplemen', {Phase.promil, Phase.hamil}),
  nursing('Menyusui', {Phase.melahirkan}, perBaby: true),
  bottle('Minum dari botol', {Phase.melahirkan}, perBaby: true),
  pumping('Perah ASI', {Phase.melahirkan}),
  milkBag('Stok ASI perah', {Phase.melahirkan}),
  diaper('Popok', {Phase.melahirkan}, perBaby: true),
  kmc('Metode kanguru', {Phase.melahirkan}, perBaby: true),
  growth('Pertumbuhan', {Phase.melahirkan}, perBaby: true),
  immunization('Imunisasi', {Phase.melahirkan}, perBaby: true),
  temperature('Suhu basal', {Phase.promil}),
  testResult('Hasil tes', {Phase.promil}),
  symptom('Gejala', {Phase.promil, Phase.pemulihan});

  const LogKind(this.label, this.phases, {this.perBaby = false});

  final String label;
  final Set<Phase> phases;
  final bool perBaby;
}

sealed class LogEntry {
  const LogEntry({required this.id, required this.at, this.baby});

  final String id;
  final DateTime at;

  /// Nomor bayi (mulai dari 1); null untuk catatan ibu.
  final int? baby;

  LogKind get kind;
}

class KickSession extends LogEntry {
  const KickSession(
      {required super.id,
      required super.at,
      required this.endedAt,
      required this.count,
      required this.target,
      required this.limit});

  final DateTime endedAt;
  final int count;
  final int target;
  final Duration limit;

  Duration get duration => endedAt.difference(at);
  bool get reachedTarget => count >= target;
  bool get ranOutOfTime => !reachedTarget && duration >= limit;

  @override
  LogKind get kind => LogKind.kick;
}

class Contraction extends LogEntry {
  const Contraction(
      {required super.id, required super.at, required this.endedAt});

  final DateTime endedAt;

  Duration get duration => endedAt.difference(at);

  @override
  LogKind get kind => LogKind.contraction;
}

enum SupplementType {
  folicAcid('Asam folat'),
  iron('Tablet tambah darah'),
  vitamin('Vitamin lainnya');

  const SupplementType(this.label);
  final String label;
}

class SupplementIntake extends LogEntry {
  const SupplementIntake(
      {required super.id, required super.at, required this.type});

  final SupplementType type;

  @override
  LogKind get kind => LogKind.supplement;
}

enum BreastSide {
  left('Kiri'),
  right('Kanan');

  const BreastSide(this.label);
  final String label;

  BreastSide get other => this == left ? right : left;
}

class Nursing extends LogEntry {
  const Nursing(
      {required super.id,
      required super.at,
      required super.baby,
      required this.left,
      required this.right,
      required this.lastSide});

  final Duration left;
  final Duration right;
  final BreastSide lastSide;

  Duration get total => left + right;

  @override
  LogKind get kind => LogKind.nursing;
}

enum MilkSource {
  expressed('ASI perah'),
  formula('Formula'),
  donor('ASI donor');

  const MilkSource(this.label);
  final String label;
}

class BottleFeed extends LogEntry {
  const BottleFeed(
      {required super.id,
      required super.at,
      required super.baby,
      required this.ml,
      required this.source});

  final int ml;
  final MilkSource source;

  @override
  LogKind get kind => LogKind.bottle;
}

class Pumping extends LogEntry {
  const Pumping(
      {required super.id,
      required super.at,
      required this.leftMl,
      required this.rightMl,
      this.duration});

  final int leftMl;
  final int rightMl;
  final Duration? duration;

  int get totalMl => leftMl + rightMl;

  @override
  LogKind get kind => LogKind.pumping;
}

enum MilkLocation {
  room('Suhu ruang'),
  fridge('Kulkas'),
  freezer('Freezer');

  const MilkLocation(this.label);
  final String label;
}

enum MilkStatus { stored, used, discarded }

class MilkBag extends LogEntry {
  const MilkBag(
      {required super.id,
      required super.at,
      required this.ml,
      required this.location,
      required this.expiresAt,
      this.thawed = false,
      this.status = MilkStatus.stored,
      this.closedAt});

  final int ml;
  final MilkLocation location;
  final DateTime expiresAt;
  final bool thawed;
  final MilkStatus status;
  final DateTime? closedAt;

  bool get isStored => status == MilkStatus.stored;
  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  @override
  LogKind get kind => LogKind.milkBag;
}

enum DiaperType {
  wet('Basah'),
  dirty('Kotor'),
  mixed('Campur');

  const DiaperType(this.label);
  final String label;
}

enum StoolColor {
  black('Hitam'),
  green('Hijau'),
  yellow('Kuning'),
  brown('Cokelat'),
  red('Merah'),
  pale('Pucat / putih');

  const StoolColor(this.label);
  final String label;

  bool get needsAttention => this == red || this == pale || this == black;
}

enum StoolConsistency {
  watery('Cair'),
  soft('Lembek'),
  firm('Padat');

  const StoolConsistency(this.label);
  final String label;
}

class Diaper extends LogEntry {
  const Diaper(
      {required super.id,
      required super.at,
      required super.baby,
      required this.type,
      this.color,
      this.consistency});

  final DiaperType type;
  final StoolColor? color;
  final StoolConsistency? consistency;

  @override
  LogKind get kind => LogKind.diaper;
}

class KmcSession extends LogEntry {
  const KmcSession(
      {required super.id,
      required super.at,
      required super.baby,
      required this.endedAt});

  final DateTime endedAt;

  Duration get duration => endedAt.difference(at);

  @override
  LogKind get kind => LogKind.kmc;
}

class GrowthMeasurement extends LogEntry {
  const GrowthMeasurement(
      {required super.id,
      required super.at,
      required super.baby,
      this.weightGram,
      this.lengthCm,
      this.headCm});

  final int? weightGram;
  final double? lengthCm;
  final double? headCm;

  @override
  LogKind get kind => LogKind.growth;
}

class Immunization extends LogEntry {
  const Immunization(
      {required super.id,
      required super.at,
      required super.baby,
      required this.dose,
      this.place = ''});

  static const maxPlaceLength = 80;

  final VaccineDose dose;
  final String place;

  @override
  LogKind get kind => LogKind.immunization;
}

class BasalTemperature extends LogEntry {
  const BasalTemperature(
      {required super.id, required super.at, required this.celsius});

  final double celsius;

  @override
  LogKind get kind => LogKind.temperature;
}

enum HomeTest {
  pregnancy('Test pack'),
  ovulation('Tes ovulasi');

  const HomeTest(this.label);
  final String label;
}

enum HomeTestResult {
  positive('Positif'),
  negative('Negatif'),
  unclear('Tidak jelas');

  const HomeTestResult(this.label);
  final String label;
}

class TestResult extends LogEntry {
  const TestResult(
      {required super.id,
      required super.at,
      required this.test,
      required this.result});

  final HomeTest test;
  final HomeTestResult result;

  @override
  LogKind get kind => LogKind.testResult;
}

enum Symptom {
  cramps('Kram perut'),
  tenderBreasts('Payudara nyeri'),
  nausea('Mual'),
  fatigue('Mudah lelah'),
  headache('Sakit kepala'),
  spotting('Flek'),
  clearMucus('Lendir bening & licin'),
  moodChange('Suasana hati berubah');

  const Symptom(this.label);
  final String label;
}

class SymptomNote extends LogEntry {
  const SymptomNote(
      {required super.id,
      required super.at,
      this.symptoms = const {},
      this.note = ''});

  final Set<Symptom> symptoms;
  final String note;

  @override
  LogKind get kind => LogKind.symptom;
}
