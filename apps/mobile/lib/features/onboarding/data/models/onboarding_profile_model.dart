import 'package:dekap/core/clinical/clinical_dates.dart';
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
        'recovery': p.recovery == null ? null : _dataToJson(p.recovery!),
        'history': _historyToJson(p.history),
        if (p.undo case final undo?)
          'undo': {
            'at': _date(undo.at),
            'phase': undo.data.phase.name,
            'data': _dataToJson(undo.data),
            'history': _historyToJson(undo.history),
          },
      };

  static List<Object?> _historyToJson(List<PhaseRecord> history) => [
        for (final r in history)
          {
            'phase': r.data.phase.name,
            'data': _dataToJson(r.data),
            'endedAt': _date(r.endedAt),
            if (r.loss case final loss?)
              'loss': {
                'closedAt': loss.closedAt.toUtc().toIso8601String(),
                if (loss.date case final date?) 'date': _date(date),
                'note': loss.note,
                if (loss.siblingsRemain) 'siblingsRemain': true,
              },
          },
      ];

  static List<PhaseRecord> _history(Object? json) => [
        for (final r in (json as List<Object?>? ?? const [])
            .cast<Map<String, Object?>>())
          PhaseRecord(
            data: _dataFromJson(Phase.values.byName(r['phase']! as String),
                r['data']! as Map<String, Object?>),
            endedAt: DateTime.parse(r['endedAt']! as String),
            loss: switch (r['loss']) {
              final Map<String, Object?> loss => Loss(
                  closedAt: DateTime.parse(loss['closedAt']! as String),
                  date: _optionalDate(loss['date']),
                  note: loss['note']! as String,
                  siblingsRemain: loss['siblingsRemain'] == true),
              _ => null,
            },
          ),
      ];

  static PhaseUndo _undo(Map<String, Object?> j) => PhaseUndo(
        at: DateTime.parse(j['at']! as String),
        data: _dataFromJson(Phase.values.byName(j['phase']! as String),
            j['data']! as Map<String, Object?>),
        history: _history(j['history']),
      );

  static DateTime? _optionalDate(Object? value) =>
      value == null ? null : DateTime.parse(value as String);

  static OnboardingProfile fromJson(Map<String, Object?> j) {
    final consent = j['consent']! as Map<String, Object?>;
    final analyticsChangedAt = consent['analyticsChangedAt'] as String?;
    final promil = j['promil'] as Map<String, Object?>?;
    final pregnancy = j['pregnancy'] as Map<String, Object?>?;
    final baby = j['baby'] as Map<String, Object?>?;
    final recovery = j['recovery'] as Map<String, Object?>?;
    final undo = j['undo'] as Map<String, Object?>?;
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
      recovery: recovery == null ? null : _recovery(recovery),
      history: _history(j['history']),
      undo: undo == null ? null : _undo(undo),
    );
  }

  static Map<String, Object?> _dataToJson(PhaseData data) => switch (data) {
        PromilData() => {
            'lastPeriodStart': _date(data.lastPeriodStart),
            'cycleLength': data.cycleLength,
          },
        PregnancyData() => {
            ..._basisToJson(data.basis),
            'changes': [
              for (final c in data.changes)
                {
                  ..._basisToJson(c.previous),
                  'changedAt': _date(c.changedAt),
                },
            ],
          },
        BabyData() => {
            'birthDate': _date(data.birthDate),
            'gestationalWeeks': data.gestationalWeeks,
            'gestationalDays': data.gestationalDays,
            'babies': [
              for (final b in data.babies)
                {
                  'number': b.number,
                  'name': b.name,
                  'weightGram': b.weightGram,
                  'lengthCm': b.lengthCm,
                  'headCircumferenceCm': b.headCircumferenceCm,
                  if (b.nicu case final nicu?) 'nicu': nicu.name,
                },
            ],
            'correctedAfterLimit': data.correctedAfterLimit,
            if (data.nursingEndedAt case final date?)
              'nursingEndedAt': _date(date),
          },
        RecoveryData() => {
            'startedAt': _date(data.startedAt),
            'bodyCare': data.bodyCare,
          },
      };

  static PhaseData _dataFromJson(Phase phase, Map<String, Object?> j) =>
      switch (phase) {
        Phase.promil => _promil(j),
        Phase.hamil => _pregnancy(j),
        Phase.melahirkan => _baby(j),
        Phase.pemulihan => _recovery(j),
      };

  static RecoveryData _recovery(Map<String, Object?> j) => RecoveryData(
        startedAt: DateTime.parse(j['startedAt']! as String),
        bodyCare: j['bodyCare']! as bool,
      );

  static PromilData _promil(Map<String, Object?> j) => PromilData(
        lastPeriodStart: DateTime.parse(j['lastPeriodStart']! as String),
        cycleLength: j['cycleLength']! as int,
      );

  static PregnancyData _pregnancy(Map<String, Object?> j) =>
      PregnancyData.from(_basis(j), changes: [
        for (final c in (j['changes'] as List<Object?>? ?? const [])
            .cast<Map<String, Object?>>())
          DueDateChange(
              previous: _basis(c),
              changedAt: DateTime.parse(c['changedAt']! as String)),
      ]);

  /// `lmp` selalu ditulis; profil versi lama hanya berisi itu.
  static Map<String, Object?> _basisToJson(DueDateBasis b) => {
        'lmp': _date(b.lmp),
        'source': b.source.name,
        if (b.scanDate case final date?) 'scanDate': _date(date),
        if (b.scanAge case final age?) 'scanAgeDays': age.totalDays,
      };

  static DueDateBasis _basis(Map<String, Object?> j) {
    final lmp = DateTime.parse(j['lmp']! as String);
    return switch (j['source']) {
      'ultrasound' => DueDateBasis.ultrasound(
          DateTime.parse(j['scanDate']! as String),
          WeeksDays.fromDays(j['scanAgeDays']! as int)),
      'provider' => DueDateBasis.provider(dueDateFromLmp(lmp)),
      _ => DueDateBasis.lastPeriod(lmp),
    };
  }

  /// Profil versi lama hanya menyimpan ukuran bayi pertama dan jumlah bayi.
  static List<Baby> _babies(Map<String, Object?> j) => switch (j['babies']) {
        final List<Object?> babies => [
            for (final b in babies.cast<Map<String, Object?>>())
              _babyItem(b, number: b['number']! as int)
          ],
        _ => [
            _babyItem(j, number: 1),
            for (var i = 2; i <= (j['babyCount']! as int); i++) Baby(number: i),
          ],
      };

  static Baby _babyItem(Map<String, Object?> j, {required int number}) => Baby(
        number: number,
        name: j['name'] as String? ?? '',
        weightGram: j['weightGram'] as int?,
        lengthCm: (j['lengthCm'] as num?)?.toDouble(),
        headCircumferenceCm: (j['headCircumferenceCm'] as num?)?.toDouble(),
        nicu: NicuStatus.values.asNameMap()[j['nicu']],
      );

  static BabyData _baby(Map<String, Object?> j) => BabyData.of(
        birthDate: DateTime.parse(j['birthDate']! as String),
        gestationalWeeks: j['gestationalWeeks'] as int?,
        gestationalDays: j['gestationalDays']! as int,
        babies: _babies(j),
        correctedAfterLimit: j['correctedAfterLimit'] as bool?,
        nursingEndedAt: _optionalDate(j['nursingEndedAt']),
      );

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
