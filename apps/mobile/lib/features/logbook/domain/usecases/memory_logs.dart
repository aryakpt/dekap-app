import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

bool belongsToRecord(LogEntry entry, PhaseRecord record) {
  final loss = record.loss;
  final start = switch (record.data) {
    PregnancyData(:final earliestStart) => earliestStart,
    BabyData(:final birthDate) => birthDate,
    _ => null,
  };
  return loss != null &&
      start != null &&
      entry.kind.phases.contains(record.data.phase) &&
      _sameBaby(entry, record.data, loss) &&
      !entry.at.isBefore(start) &&
      !entry.at.isAfter(loss.closedAt);
}

/// Catatan ibu, seperti perah ASI, tetap aktif selama saudara kembarnya ada.
bool _sameBaby(LogEntry entry, PhaseData data, Loss loss) =>
    data is! BabyData ||
    (entry.baby == null
        ? !loss.siblingsRemain
        : data.babyOf(entry.baby!) != null);

List<LogEntry> logsOfMemory(
        List<LogEntry> entries, Iterable<PhaseRecord> records) =>
    [
      for (final e in entries)
        if (records.any((r) => belongsToRecord(e, r))) e
    ];

/// Setelah selesai menyusui, stok ASI perah tetap tampil sampai habis.
Set<LogKind> visibleKinds(PhaseData? data, {required bool hasStoredMilk}) => {
      for (final kind in LogKind.values)
        if (kind.phases.contains(data?.phase) &&
            !(data is BabyData &&
                data.nursingEndedAt != null &&
                (kind == LogKind.nursing ||
                    kind == LogKind.pumping ||
                    kind == LogKind.milkBag && !hasStoredMilk)))
          kind
    };
