import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/memory_logs.dart';
import 'package:dekap/features/onboarding/data/models/onboarding_profile_model.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:dekap/features/onboarding/domain/usecases/suggest_phase_data.dart';
import 'package:dekap/features/profile/domain/usecases/delete_memory.dart';
import 'package:dekap/features/profile/domain/usecases/end_with_loss.dart';
import 'package:dekap/features/profile/domain/usecases/switch_phase.dart';
import 'package:dekap/features/profile/domain/usecases/undo_phase_switch.dart';
import 'package:dekap/features/profile/domain/usecases/update_phase_data.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements OnboardingRepository {
  OnboardingProfile? saved;

  @override
  OnboardingProfile? getProfile() => saved;

  @override
  Future<void> saveProfile(OnboardingProfile profile) async => saved = profile;

  @override
  Future<void> clearProfile() async => saved = null;
}

void main() {
  final today = DateTime(2026, 12, 25);
  final now = DateTime(2026, 12, 25, 9);
  final promil =
      PromilData(lastPeriodStart: DateTime(2026, 9, 1), cycleLength: 30);
  final pregnancy = PregnancyData(lmp: DateTime(2026, 9, 1));
  late _FakeRepository repo;

  setUp(() => repo = _FakeRepository());

  OnboardingProfile profile(PhaseData data,
          [List<PhaseRecord> history = const []]) =>
      OnboardingProfile.withData(
          consent:
              Consent(acceptedAt: DateTime.utc(2026, 8, 1), analytics: false),
          data: data,
          history: history);

  Future<OnboardingProfile> end(OnboardingProfile p,
          {DateTime? date, String note = ''}) =>
      EndWithLoss(repo)(p, today: today, now: now, date: date, note: note);

  group('EndWithLoss', () {
    test('kehamilan masuk Kenangan dan fase menjadi Pemulihan', () async {
      final p = await end(profile(pregnancy),
          date: DateTime(2026, 12, 24), note: ' untukmu ');
      expect(p.phase, Phase.pemulihan);
      expect(p.recovery!.bodyCare, isTrue);
      final memory = p.memories.single;
      expect(memory.data, pregnancy);
      expect(memory.loss!.note, 'untukmu');
      expect(memory.loss!.date, DateTime(2026, 12, 24));
    });

    test('kehilangan bayi ikut menyimpan kehamilannya', () async {
      final older = PhaseRecord(
          data: BabyData(birthDate: DateTime(2024), weightGram: 3000),
          endedAt: DateTime(2025));
      final baby = BabyData(birthDate: DateTime(2026, 12, 1), weightGram: 900);
      final p = await end(profile(baby, [
        older,
        PhaseRecord(
            data: PregnancyData(lmp: DateTime(2026, 5, 1)),
            endedAt: DateTime(2026, 12, 1)),
      ]));
      expect(p.memories, hasLength(2));
      expect(p.history.first.isMemory, isFalse);
      expect(p.recovery!.bodyCare, isTrue);
    });

    test('tanda bahaya nifas hanya sampai 6 minggu setelah melahirkan',
        () async {
      final p = await end(
          profile(BabyData(birthDate: DateTime(2026, 6, 1), weightGram: 3000)));
      expect(p.recovery!.bodyCare, isFalse);
    });

    test('menolak fase, tanggal, dan catatan yang tidak sah', () {
      expect(end(profile(promil)), throwsArgumentError);
      expect(end(profile(pregnancy), date: DateTime(2026, 12, 26)),
          throwsArgumentError);
      expect(end(profile(pregnancy), date: DateTime(2026, 8, 1)),
          throwsArgumentError);
      expect(end(profile(pregnancy), note: 'a' * 1001), throwsArgumentError);
    });
  });

  test('fase berikutnya tidak menyarankan data kehamilan yang berakhir',
      () async {
    final p = await end(
        profile(pregnancy, [PhaseRecord(data: promil, endedAt: today)]));
    expect(suggestPhaseData(p, Phase.hamil, today: today).dueDateBasis, isNull);
    expect(suggestPhaseData(p, Phase.promil, today: today).date, isNull);
    final next = await SwitchPhase(repo)(p, promil, today: today);
    expect(next.memories, hasLength(1));
    expect(next.history.any((r) => r.data is RecoveryData), isFalse);
  });

  group('UndoPhaseSwitch', () {
    test('mengembalikan data dan riwayat persis seperti semula', () async {
      final before =
          profile(pregnancy, [PhaseRecord(data: promil, endedAt: today)]);
      final undone =
          await UndoPhaseSwitch(repo)(await end(before), today: today);
      expect(OnboardingProfileModel.toJson(undone),
          OnboardingProfileModel.toJson(before));
    });

    test('tersedia sampai hari ke-7, juga setelah data diubah', () async {
      var p = await SwitchPhase(repo)(profile(promil), pregnancy, today: today);
      p = await UpdatePhaseData(repo)(
          p, PregnancyData(lmp: DateTime(2026, 9, 5)),
          today: today);
      final last = await UndoPhaseSwitch(repo)(p, today: DateTime(2027, 1, 1));
      expect(last.data, promil);
      expect(UndoPhaseSwitch(repo)(p, today: DateTime(2027, 1, 2)),
          throwsStateError);
    });
  });

  test('hapus Kenangan tidak menyisakan salinan di data tersimpan', () async {
    final p = await end(profile(pregnancy), note: 'rahasia');
    final deleted = await DeleteMemory(repo)(p, p.memories.single.loss!);
    expect(deleted.memories, isEmpty);
    expect(deleted.undo, isNull);
    final json = OnboardingProfileModel.toJson(repo.saved!).toString();
    expect(json, isNot(contains('rahasia')));
    expect(json, isNot(contains('lmp')));
  });

  test('Kenangan, pembatalan, dan selesai menyusui tersimpan', () async {
    final baby = BabyData(
        birthDate: DateTime(2026, 12, 1),
        weightGram: 2900,
        nursingEndedAt: today);
    final p = await end(profile(baby), date: today, note: 'n');
    final json = OnboardingProfileModel.toJson(p);
    final read = OnboardingProfileModel.fromJson(json);
    expect(OnboardingProfileModel.toJson(read), json);
    expect(read.undo!.data, baby);
    expect(read.recovery, p.recovery);
  });

  test('catatan harian milik Kenangan dibatasi masa dan jenisnya', () async {
    final p = await end(profile(pregnancy));
    SupplementIntake intake(String id, DateTime at) =>
        SupplementIntake(id: id, at: at, type: SupplementType.folicAcid);
    final logs = logsOfMemory([
      intake('sebelum', DateTime(2026, 8, 1)),
      intake('selama', DateTime(2026, 10, 1)),
      intake('sesudah', DateTime(2026, 12, 25, 10)),
      SymptomNote(id: 'gejala', at: DateTime(2026, 10, 1)),
    ], p.memories);
    expect(logs.map((e) => e.id), ['selama']);
  });

  test('selesai menyusui menyembunyikan catatannya, stok tampil sampai habis',
      () {
    final baby = BabyData(birthDate: DateTime(2026), weightGram: 3000);
    final ended = baby.withNursingEndedAt(today);
    expect(visibleKinds(baby, hasStoredMilk: false),
        containsAll([LogKind.nursing, LogKind.pumping, LogKind.milkBag]));
    expect(
        visibleKinds(ended, hasStoredMilk: false)
            .intersection({LogKind.nursing, LogKind.pumping, LogKind.milkBag}),
        isEmpty);
    expect(visibleKinds(ended, hasStoredMilk: true),
        containsAll([LogKind.milkBag, LogKind.bottle]));
  });
}
