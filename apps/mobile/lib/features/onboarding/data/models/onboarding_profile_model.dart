import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

abstract final class OnboardingProfileModel {
  static Map<String, Object?> toJson(OnboardingProfile p) => {
        'consent': {
          'acceptedAt': p.consent.acceptedAt.toUtc().toIso8601String(),
          'analytics': p.consent.analytics,
          'policyVersion': p.consent.policyVersion,
        },
        'phase': p.phase.name,
        'promil': p.promil == null
            ? null
            : {
                'lastPeriodStart': _date(p.promil!.lastPeriodStart),
                'cycleLength': p.promil!.cycleLength
              },
        'pregnancy':
            p.pregnancy == null ? null : {'lmp': _date(p.pregnancy!.lmp)},
        'baby': p.baby == null
            ? null
            : {
                'birthDate': _date(p.baby!.birthDate),
                'gestationalWeeks': p.baby!.gestationalWeeks,
                'gestationalDays': p.baby!.gestationalDays,
                'weightGram': p.baby!.weightGram,
                'lengthCm': p.baby!.lengthCm,
                'headCircumferenceCm': p.baby!.headCircumferenceCm,
                'babyCount': p.baby!.babyCount,
              },
      };

  static OnboardingProfile fromJson(Map<String, Object?> j) {
    final consent = j['consent']! as Map<String, Object?>;
    final promil = j['promil'] as Map<String, Object?>?;
    final pregnancy = j['pregnancy'] as Map<String, Object?>?;
    final baby = j['baby'] as Map<String, Object?>?;
    return OnboardingProfile(
      consent: Consent(
        acceptedAt: DateTime.parse(consent['acceptedAt']! as String),
        analytics: consent['analytics']! as bool,
        policyVersion: consent['policyVersion']! as String,
      ),
      phase: Phase.values.byName(j['phase']! as String),
      promil: promil == null
          ? null
          : PromilData(
              lastPeriodStart:
                  DateTime.parse(promil['lastPeriodStart']! as String),
              cycleLength: promil['cycleLength']! as int,
            ),
      pregnancy: pregnancy == null
          ? null
          : PregnancyData(lmp: DateTime.parse(pregnancy['lmp']! as String)),
      baby: baby == null
          ? null
          : BabyData(
              birthDate: DateTime.parse(baby['birthDate']! as String),
              gestationalWeeks: baby['gestationalWeeks'] as int?,
              gestationalDays: baby['gestationalDays']! as int,
              weightGram: baby['weightGram']! as int,
              lengthCm: (baby['lengthCm'] as num?)?.toDouble(),
              headCircumferenceCm:
                  (baby['headCircumferenceCm'] as num?)?.toDouble(),
              babyCount: baby['babyCount']! as int,
            ),
    );
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
