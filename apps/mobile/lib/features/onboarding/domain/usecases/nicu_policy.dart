import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

const nicuBeforeWeeks = 32;
const nicuBelowGram = 1500;
const nicuMaxMonths = 6;

/// Setelah usia ini Dekap tidak lagi menawarkan tampilan perawatan.
bool canStartNicu(BabyData data, DateTime today) =>
    today.isBefore(addMonths(data.birthDate, nicuMaxMonths));

Baby? babyToAskNicu(BabyData data, DateTime today) {
  if (!canStartNicu(data, today)) return null;
  final early =
      data.gestationalWeeks != null && data.gestationalWeeks! < nicuBeforeWeeks;
  for (final b in data.babies) {
    final small = b.weightGram != null && b.weightGram! < nicuBelowGram;
    if (b.nicu == null && (early || small)) return b;
  }
  return null;
}
