import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/domain/repositories/onboarding_repository.dart';

class EndWithLoss {
  const EndWithLoss(this._repository);

  static const maxNoteLength = 1000;

  /// Masa pemulihan tubuh setelah melahirkan.
  static const _postpartumDays = 6 * 7;

  final OnboardingRepository _repository;

  Future<OnboardingProfile> call(OnboardingProfile current,
      {required DateTime today,
      required DateTime now,
      DateTime? date,
      String note = ''}) async {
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
    final loss = Loss(closedAt: now.toUtc(), date: date, note: note.trim());
    final history = current.history;
    // Kehamilan bayi ini ikut disimpan di Kenangan, bukan di riwayat biasa.
    final withPregnancy = data is BabyData &&
        history.isNotEmpty &&
        !history.last.isMemory &&
        _isPregnancyOf(history.last.data, data);
    final updated = OnboardingProfile.withData(
      consent: current.consent,
      data: RecoveryData(
        startedAt: today,
        bodyCare: data is PregnancyData ||
            daysBetween(started, date ?? today) <= _postpartumDays,
      ),
      history: [
        ...withPregnancy ? history.take(history.length - 1) : history,
        if (withPregnancy)
          PhaseRecord(
              data: history.last.data,
              endedAt: history.last.endedAt,
              loss: loss),
        PhaseRecord(data: data, endedAt: today, loss: loss),
      ],
      undo: PhaseUndo.of(current, at: today),
    );
    await _repository.saveProfile(updated);
    return updated;
  }

  static bool _isPregnancyOf(PhaseData previous, BabyData baby) {
    if (previous is! PregnancyData) return false;
    final days = daysBetween(previous.earliestStart, baby.birthDate);
    return days >= 0 && days <= maxPregnancyDays;
  }
}
