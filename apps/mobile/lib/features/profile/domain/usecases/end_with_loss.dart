import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class EndWithLoss {
  const EndWithLoss(this._repository);

  static const maxNoteLength = 1000;

  /// Masa pemulihan tubuh setelah melahirkan.
  static const _postpartumDays = 6 * 7;

  final OnboardingRepository _repository;

  /// [babies] berisi nomor bayi kembar yang ditutup; null berarti semua.
  Future<OnboardingProfile> call(OnboardingProfile current,
      {required DateTime today,
      required DateTime now,
      DateTime? date,
      String note = '',
      Set<int>? babies}) async {
    final data = current.data;
    final started = switch (data) {
      PregnancyData(:final earliestStart) => earliestStart,
      BabyData(:final birthDate) => birthDate,
      _ => throw ArgumentError('Fase ini tidak punya kehamilan atau bayi'),
    };
    if (date != null && (date.isBefore(started) || date.isAfter(today))) {
      throw ArgumentError('Tanggal di luar masa kehamilan atau usia bayi');
    }
    if (note.length > maxNoteLength) {
      throw ArgumentError('Catatan terlalu panjang');
    }
    if (babies != null &&
        (data is! BabyData ||
            babies.isEmpty ||
            babies.any((n) => data.babyOf(n) == null))) {
      throw ArgumentError('Bayi yang dipilih tidak ada');
    }
    final siblings = data is BabyData && babies != null
        ? [
            for (final b in data.babies)
              if (!babies.contains(b.number)) b
          ]
        : const <Baby>[];
    final loss = Loss(
        closedAt: now.toUtc(),
        date: date,
        note: note.trim(),
        siblingsRemain: siblings.isNotEmpty);
    final updated = data is BabyData && siblings.isNotEmpty
        ? _closeSome(current, data, siblings, loss, today: today)
        : _closeAll(current, started, loss, today: today);
    await _repository.saveProfile(updated);
    return updated;
  }

  static OnboardingProfile _closeSome(OnboardingProfile current, BabyData data,
          List<Baby> siblings, Loss loss,
          {required DateTime today}) =>
      OnboardingProfile.withData(
        consent: current.consent,
        data: data.withBabies(siblings),
        history: [
          ...current.history,
          PhaseRecord(
              data: data.withBabies([
                for (final b in data.babies)
                  if (!siblings.contains(b)) b
              ]),
              endedAt: today,
              loss: loss),
        ],
        undo: PhaseUndo.of(current, at: today),
      );

  static OnboardingProfile _closeAll(
      OnboardingProfile current, DateTime started, Loss loss,
      {required DateTime today}) {
    final data = current.data;
    // Kehamilan bayi ini ikut disimpan di Kenangan, bukan di riwayat biasa.
    final last = current.history.lastIndexWhere((r) => !r.isMemory);
    final pregnancy = data is BabyData &&
            last >= 0 &&
            _isPregnancyOf(current.history[last].data, data)
        ? last
        : null;
    return OnboardingProfile.withData(
      consent: current.consent,
      data: RecoveryData(
        startedAt: today,
        bodyCare: data is PregnancyData ||
            daysBetween(started, loss.date ?? today) <= _postpartumDays,
      ),
      history: [
        for (final (i, r) in current.history.indexed)
          i == pregnancy
              ? PhaseRecord(data: r.data, endedAt: r.endedAt, loss: loss)
              : r,
        PhaseRecord(data: data, endedAt: today, loss: loss),
      ],
      undo: PhaseUndo.of(current, at: today),
    );
  }

  static bool _isPregnancyOf(PhaseData previous, BabyData baby) {
    if (previous is! PregnancyData) return false;
    final days = daysBetween(previous.earliestStart, baby.birthDate);
    return days >= 0 && days <= maxPregnancyDays;
  }
}
