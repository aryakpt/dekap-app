import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';

DateTime? _startOf(PhaseData data) => switch (data) {
      PregnancyData(:final earliestStart) => earliestStart,
      BabyData(:final birthDate) => birthDate,
      RecoveryData(:final startedAt) => startedAt,
      PromilData() => null,
    };

bool _during(Appointment a, PhaseData data) {
  final start = _startOf(data);
  return a.phase == data.phase &&
      (start == null || !a.createdAt.isBefore(start));
}

bool appointmentInMemory(Appointment a, PhaseRecord record) {
  final loss = record.loss;
  final data = record.data;
  return loss != null &&
      _during(a, data) &&
      !a.createdAt.isAfter(loss.closedAt) &&
      (data is! BabyData ||
          (a.baby == null
              ? !loss.siblingsRemain
              : data.babyOf(a.baby!) != null));
}

/// Jadwal dari fase lain atau dari Kenangan tidak tampil dan tidak
/// mengirim pengingat.
List<Appointment> activeAppointments(
    OnboardingProfile? profile, Iterable<Appointment> all) {
  final data = profile?.data;
  if (data == null) return const [];
  return [
    for (final a in all)
      if (_during(a, data) &&
          (a.baby == null ||
              data is! BabyData ||
              data.babyOf(a.baby!) != null) &&
          !profile!.memories.any((r) => appointmentInMemory(a, r)))
        a
  ]..sort((a, b) => a.at.compareTo(b.at));
}
