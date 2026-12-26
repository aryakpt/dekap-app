import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

List<(String, String)> phaseDetails(PhaseData data) => switch (data) {
      PromilData() => [
          ('Haid terakhir', formatTanggal(data.lastPeriodStart)),
          ('Panjang siklus', '${data.cycleLength} hari'),
        ],
      PregnancyData() => [
          ('Perkiraan lahir (HPL)', formatTanggal(data.dueDate)),
          ('Dihitung dari', basisLabel(data.basis)),
        ],
      BabyData() => [
          ('Tanggal lahir', formatTanggal(data.birthDate)),
          (
            'Usia kehamilan saat lahir',
            data.gestationalWeeks == null
                ? 'Tidak diketahui'
                : WeeksDays(data.gestationalWeeks!, data.gestationalDays).label
          ),
          if (data.babies case [final baby]) ...[
            if (baby.name.isNotEmpty) ('Nama panggilan', baby.name),
            (
              'Berat lahir',
              baby.weightGram == null
                  ? 'Belum diisi'
                  : formatGram(baby.weightGram!)
            ),
            if (baby.lengthCm case final cm?)
              ('Panjang lahir', '${formatUkuran(cm)} cm'),
            if (baby.headCircumferenceCm case final cm?)
              ('Lingkar kepala', '${formatUkuran(cm)} cm'),
          ] else ...[
            ('Jumlah bayi', 'Kembar ${data.babyCount}'),
            for (final baby in data.babies) (baby.label, birthSize(baby)),
          ],
        ],
      RecoveryData() => [('Sejak', formatTanggal(data.startedAt))],
    };

String birthSize(Baby baby) {
  final parts = [
    if (baby.weightGram case final gram?) formatGram(gram),
    if (baby.lengthCm case final cm?) '${formatUkuran(cm)} cm',
    if (baby.headCircumferenceCm case final cm?)
      'kepala ${formatUkuran(cm)} cm',
  ];
  return parts.isEmpty ? 'Ukuran lahir belum diisi' : parts.join(' · ');
}

String basisLabel(DueDateBasis basis) => switch (basis.source) {
      DueDateSource.lastPeriod => 'Haid terakhir ${formatTanggal(basis.lmp)}',
      DueDateSource.ultrasound =>
        'USG ${formatTanggal(basis.scanDate!)}, usia ${basis.scanAge!.label}',
      DueDateSource.provider => 'Tanggal dari dokter atau bidan',
    };

String phaseSummary(PhaseData data) => switch (data) {
      PromilData() => 'Haid terakhir ${formatTanggal(data.lastPeriodStart)}',
      PregnancyData() => 'Perkiraan lahir ${formatTanggal(data.dueDate)}',
      BabyData() => 'Lahir ${formatTanggal(data.birthDate)}',
      RecoveryData() => 'Sejak ${formatTanggal(data.startedAt)}',
    };
