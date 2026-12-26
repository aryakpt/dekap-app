import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

const askBirthAfterDays = 7;
const askWeightDays = 28;

/// Jumlah hari lewat dari HPL bila sudah waktunya bertanya, selain itu null.
int? overdueDaysToAsk(PregnancyData data, DateTime today) {
  final days = daysBetween(data.dueDate, today);
  return days >= askBirthAfterDays ? days : null;
}

List<Baby> babiesMissingWeight(BabyData data, DateTime today) =>
    daysBetween(data.birthDate, today) > askWeightDays
        ? const []
        : [
            for (final b in data.babies)
              if (b.weightGram == null) b
          ];
