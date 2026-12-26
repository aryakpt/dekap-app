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
          ('Berat lahir', formatGram(data.weightGram)),
          if (data.lengthCm != null)
            ('Panjang lahir', '${formatUkuran(data.lengthCm)} cm'),
          if (data.headCircumferenceCm != null)
            ('Lingkar kepala', '${formatUkuran(data.headCircumferenceCm)} cm'),
          if (data.babyCount > 1) ('Jumlah bayi', 'Kembar ${data.babyCount}'),
        ],
      RecoveryData() => [('Sejak', formatTanggal(data.startedAt))],
    };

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
