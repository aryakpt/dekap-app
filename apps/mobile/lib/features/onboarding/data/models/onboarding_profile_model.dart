import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';

abstract final class OnboardingProfileModel {
  static Map<String, Object?> toJson(OnboardingProfile p) => {
        'consent': {
          'acceptedAt': p.consent.acceptedAt.toUtc().toIso8601String(),
          'analytics': p.consent.analytics,
          'analyticsChangedAt':
              p.consent.analyticsChangedAt?.toUtc().toIso8601String(),
          'policyVersion': p.consent.policyVersion,
        },
        'phase': p.phase.name,
        'promil': p.promil == null ? null : _dataToJson(p.promil!),
        'pregnancy': p.pregnancy == null ? null : _dataToJson(p.pregnancy!),
        'baby': p.baby == null ? null : _dataToJson(p.baby!),
        'history': [
          for (final r in p.history)
            {
              'phase': r.data.phase.name,
              'data': _dataToJson(r.data),
              'endedAt': _date(r.endedAt),
            },
        ],
      };

  static OnboardingProfile fromJson(Map<String, Object?> j) {
    final consent = j['consent']! as Map<String, Object?>;
    final analyticsChangedAt = consent['analyticsChangedAt'] as String?;
    final promil = j['promil'] as Map<String, Object?>?;
    final pregnancy = j['pregnancy'] as Map<String, Object?>?;
    final baby = j['baby'] as Map<String, Object?>?;
    final history = j['history'] as List<Object?>? ?? const [];
    return OnboardingProfile(
      consent: Consent(
        acceptedAt: DateTime.parse(consent['acceptedAt']! as String),
        analytics: consent['analytics']! as bool,
        analyticsChangedAt: analyticsChangedAt == null
            ? null
            : DateTime.parse(analyticsChangedAt),
        policyVersion: consent['policyVersion']! as String,
      ),
      phase: Phase.values.byName(j['phase']! as String),
      promil: promil == null ? null : _promil(promil),
      pregnancy: pregnancy == null ? null : _pregnancy(pregnancy),
      baby: baby == null ? null : _baby(baby),
      history: [
        for (final r in history.cast<Map<String, Object?>>())
          PhaseRecord(
            data: _dataFromJson(Phase.values.byName(r['phase']! as String),
                r['data']! as Map<String, Object?>),
            endedAt: DateTime.parse(r['endedAt']! as String),
          ),
      ],
    );
  }

  static Map<String, Object?> _dataToJson(PhaseData data) => switch (data) {
        PromilData() => {
            'lastPeriodStart': _date(data.lastPeriodStart),
            'cycleLength': data.cycleLength,
          },
        PregnancyData() => {'lmp': _date(data.lmp)},
        BabyData() => {
            'birthDate': _date(data.birthDate),
            'gestationalWeeks': data.gestationalWeeks,
            'gestationalDays': data.gestationalDays,
            'weightGram': data.weightGram,
            'lengthCm': data.lengthCm,
            'headCircumferenceCm': data.headCircumferenceCm,
            'babyCount': data.babyCount,
          },
      };

  static PhaseData _dataFromJson(Phase phase, Map<String, Object?> j) =>
      switch (phase) {
        Phase.promil => _promil(j),
        Phase.hamil => _pregnancy(j),
        Phase.melahirkan => _baby(j),
      };

  static PromilData _promil(Map<String, Object?> j) => PromilData(
        lastPeriodStart: DateTime.parse(j['lastPeriodStart']! as String),
        cycleLength: j['cycleLength']! as int,
      );

  static PregnancyData _pregnancy(Map<String, Object?> j) =>
      PregnancyData(lmp: DateTime.parse(j['lmp']! as String));

  static BabyData _baby(Map<String, Object?> j) => BabyData(
        birthDate: DateTime.parse(j['birthDate']! as String),
        gestationalWeeks: j['gestationalWeeks'] as int?,
        gestationalDays: j['gestationalDays']! as int,
        weightGram: j['weightGram']! as int,
        lengthCm: (j['lengthCm'] as num?)?.toDouble(),
        headCircumferenceCm: (j['headCircumferenceCm'] as num?)?.toDouble(),
        babyCount: j['babyCount']! as int,
      );

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
