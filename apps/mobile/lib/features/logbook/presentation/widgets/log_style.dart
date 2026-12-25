import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:material_ui/material_ui.dart';

IconData logIcon(LogKind kind) => switch (kind) {
      LogKind.kick => Icons.touch_app_rounded,
      LogKind.contraction => Icons.timer_rounded,
      LogKind.supplement => Icons.medication_rounded,
      LogKind.nursing => Icons.child_care_rounded,
      LogKind.bottle => Icons.local_drink_rounded,
      LogKind.pumping => Icons.water_drop_rounded,
      LogKind.milkBag => Icons.kitchen_rounded,
      LogKind.diaper => Icons.baby_changing_station_rounded,
      LogKind.kmc => Icons.favorite_rounded,
      LogKind.growth => Icons.monitor_weight_rounded,
      LogKind.temperature => Icons.thermostat_rounded,
      LogKind.testResult => Icons.science_rounded,
      LogKind.symptom => Icons.mood_rounded,
    };

DekapTint logTint(BuildContext context, LogKind kind) {
  final d = context.dekapDecor;
  return switch (kind) {
    LogKind.contraction ||
    LogKind.nursing ||
    LogKind.pumping ||
    LogKind.symptom =>
      d.clay,
    LogKind.supplement ||
    LogKind.kmc ||
    LogKind.growth ||
    LogKind.milkBag ||
    LogKind.testResult =>
      d.sage,
    _ => d.peach,
  };
}

String describeLog(LogEntry e) => switch (e) {
      KickSession() => '${e.count} gerakan dalam ${formatDurasi(e.duration)}',
      Contraction() => 'Lama ${formatDurasi(e.duration)}',
      SupplementIntake() => e.type.label,
      Nursing() => 'Menyusui ${formatDurasi(e.total)}',
      BottleFeed() => '${e.source.label} ${e.ml} ml',
      Pumping() => '${e.totalMl} ml',
      MilkBag() => 'ASI perah ${e.ml} ml',
      Diaper() => e.type.label,
      KmcSession() => 'Mendekap ${formatDurasi(e.duration)}',
      GrowthMeasurement() => [
          if (e.weightGram != null) formatGram(e.weightGram!),
          if (e.lengthCm != null) '${formatUkuran(e.lengthCm)} cm',
          if (e.headCm != null) 'kepala ${formatUkuran(e.headCm)} cm',
        ].join(' · '),
      BasalTemperature() => '${formatUkuran(e.celsius)} °C',
      TestResult() => '${e.test.label}: ${e.result.label.toLowerCase()}',
      SymptomNote() => e.symptoms.isEmpty
          ? 'Catatan'
          : e.symptoms.map((s) => s.label).join(', '),
    };

String? logDetail(LogEntry e) => switch (e) {
      KickSession() when e.ranOutOfTime => 'Target belum tercapai',
      KickSession() when !e.reachedTarget => 'Dihentikan lebih awal',
      Nursing() =>
        'Kiri ${formatDurasi(e.left)}, kanan ${formatDurasi(e.right)}',
      Pumping() => [
          'Kiri ${e.leftMl} ml, kanan ${e.rightMl} ml',
          if (e.duration != null) formatDurasi(e.duration!),
        ].join(' · '),
      Diaper(:final color, :final consistency)
          when color != null || consistency != null =>
        [color?.label, consistency?.label].nonNulls.join(' · '),
      SymptomNote(:final note) when note.isNotEmpty => note,
      _ => null,
    };
