import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

const correctedAgeLimitMonths = 24;

DateTime correctedAgeLimit(BabyData baby) =>
    addMonths(baby.birthDate, correctedAgeLimitMonths);

bool usesCorrectedAge(BabyData baby, DateTime day) =>
    baby.isPremature &&
    (day.isBefore(correctedAgeLimit(baby)) ||
        (baby.correctedAfterLimit ?? false));

bool needsCorrectedAgeDecision(BabyData baby, DateTime today) =>
    baby.isPremature &&
    baby.correctedAfterLimit == null &&
    !today.isBefore(correctedAgeLimit(baby));
