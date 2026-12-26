import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:material_ui/material_ui.dart';

DekapArt logArt(LogKind kind) => switch (kind) {
      LogKind.kick => DekapArt.foot,
      LogKind.contraction => DekapArt.timer,
      LogKind.supplement => DekapArt.vitamin,
      LogKind.nursing => DekapArt.nursing,
      LogKind.bottle => DekapArt.bottle,
      LogKind.pumping => DekapArt.pump,
      LogKind.milkBag => DekapArt.milk,
      LogKind.diaper => DekapArt.diaper,
      LogKind.kmc => DekapArt.kangaroo,
      LogKind.growth => DekapArt.scale,
      LogKind.immunization => DekapArt.vaccine,
      LogKind.temperature => DekapArt.thermometer,
      LogKind.testResult => DekapArt.testPack,
      LogKind.symptom => DekapArt.neutralFace,
    };

DekapTint logTint(BuildContext context, LogKind kind) {
  final d = context.dekapDecor;
  return switch (kind) {
    LogKind.nursing || LogKind.kick || LogKind.testResult => d.lilac,
    LogKind.kmc || LogKind.contraction => d.coral,
    LogKind.diaper || LogKind.symptom => d.butter,
    LogKind.supplement || LogKind.growth => d.mint,
    LogKind.temperature ||
    LogKind.bottle ||
    LogKind.pumping ||
    LogKind.milkBag ||
    LogKind.immunization =>
      d.sky,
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
      Immunization() => e.dose.label,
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
      Immunization(:final place) when place.isNotEmpty => place,
      SymptomNote(:final note) when note.isNotEmpty => note,
      _ => null,
    };
