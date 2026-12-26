import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';

enum VisitStatus { done, upcoming, due, late }

class ImmunizationVisit {
  const ImmunizationVisit(
      {required this.month,
      required this.date,
      required this.given,
      required this.status});

  final int month;
  final DateTime date;
  final Map<VaccineDose, Immunization> given;
  final VisitStatus status;

  List<VaccineDose> get doses => VaccineDose.at(month);
  List<VaccineDose> get missing => [
        for (final d in doses)
          if (!given.containsKey(d)) d
      ];

  /// Vaksin khusus daerah tertentu tidak ditagih ke semua orang.
  bool get needsVisit => missing.any((d) => !d.regional);
}

/// Memakai tanggal lahir, juga untuk bayi prematur.
List<ImmunizationVisit> immunizationPlan(DateTime birthDate,
    {required Iterable<Immunization> given, required DateTime today}) {
  final byDose = {for (final i in given) i.dose: i};
  return [
    for (final month in VaccineDose.months)
      () {
        final date = addMonths(birthDate, month);
        final doses = VaccineDose.at(month);
        final needed = doses.any((d) => !d.regional && !byDose.containsKey(d));
        final complete = doses.every(byDose.containsKey);
        return ImmunizationVisit(
          month: month,
          date: date,
          given: {
            for (final d in doses)
              if (byDose[d] case final record?) d: record
          },
          status: complete
              ? VisitStatus.done
              : today.isBefore(date) || !needed
                  ? VisitStatus.upcoming
                  : today.isBefore(addMonths(birthDate, month + 1))
                      ? VisitStatus.due
                      : VisitStatus.late,
        );
      }()
  ];
}
