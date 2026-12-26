import 'dart:convert';

import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/entities/vaccine_dose.dart';

abstract final class LogEntryModel {
  static LogRow toRow(LogEntry e) => LogRow(
        id: e.id,
        kind: e.kind.name,
        at: utc(e.at),
        body: jsonEncode({if (e.baby != null) 'baby': e.baby, ..._body(e)}),
      );

  /// Null untuk jenis catatan dari versi aplikasi yang lebih baru.
  static LogEntry? fromRow(LogRow row) {
    final kind = LogKind.values.asNameMap()[row.kind];
    if (kind == null) return null;
    final j = jsonDecode(row.body) as Map<String, Object?>;
    final id = row.id;
    final at = local(row.at);
    final baby = j['baby'] as int?;
    return switch (kind) {
      LogKind.kick => KickSession(
          id: id,
          at: at,
          endedAt: local(j['endedAt']),
          count: j['count']! as int,
          target: j['target']! as int,
          limit: seconds(j['limit'])!,
        ),
      LogKind.contraction =>
        Contraction(id: id, at: at, endedAt: local(j['endedAt'])),
      LogKind.supplement => SupplementIntake(
          id: id, at: at, type: _enum(SupplementType.values, j['type'])!),
      LogKind.nursing => Nursing(
          id: id,
          at: at,
          baby: baby,
          left: seconds(j['left'])!,
          right: seconds(j['right'])!,
          lastSide: _enum(BreastSide.values, j['lastSide'])!,
        ),
      LogKind.bottle => BottleFeed(
          id: id,
          at: at,
          baby: baby,
          ml: j['ml']! as int,
          source: _enum(MilkSource.values, j['source'])!,
        ),
      LogKind.pumping => Pumping(
          id: id,
          at: at,
          leftMl: j['leftMl']! as int,
          rightMl: j['rightMl']! as int,
          duration: seconds(j['duration']),
        ),
      LogKind.milkBag => MilkBag(
          id: id,
          at: at,
          ml: j['ml']! as int,
          location: _enum(MilkLocation.values, j['location'])!,
          expiresAt: local(j['expiresAt']),
          thawed: j['thawed']! as bool,
          status: _enum(MilkStatus.values, j['status'])!,
          closedAt: j['closedAt'] == null ? null : local(j['closedAt']),
        ),
      LogKind.diaper => Diaper(
          id: id,
          at: at,
          baby: baby,
          type: _enum(DiaperType.values, j['type'])!,
          color: _enum(StoolColor.values, j['color']),
          consistency: _enum(StoolConsistency.values, j['consistency']),
        ),
      LogKind.kmc =>
        KmcSession(id: id, at: at, baby: baby, endedAt: local(j['endedAt'])),
      LogKind.growth => GrowthMeasurement(
          id: id,
          at: at,
          baby: baby,
          weightGram: j['weightGram'] as int?,
          lengthCm: (j['lengthCm'] as num?)?.toDouble(),
          headCm: (j['headCm'] as num?)?.toDouble(),
        ),
      LogKind.immunization => Immunization(
          id: id,
          at: at,
          baby: baby,
          dose: _enum(VaccineDose.values, j['dose'])!,
          place: j['place']! as String,
        ),
      LogKind.temperature => BasalTemperature(
          id: id, at: at, celsius: (j['celsius']! as num).toDouble()),
      LogKind.testResult => TestResult(
          id: id,
          at: at,
          test: _enum(HomeTest.values, j['test'])!,
          result: _enum(HomeTestResult.values, j['result'])!,
        ),
      LogKind.symptom => SymptomNote(
          id: id,
          at: at,
          symptoms: {
            for (final s in j['symptoms']! as List<Object?>)
              _enum(Symptom.values, s)!,
          },
          note: j['note']! as String,
        ),
    };
  }

  static String utc(DateTime d) => d.toUtc().toIso8601String();

  static DateTime local(Object? iso) =>
      DateTime.parse(iso! as String).toLocal();

  static Duration? seconds(Object? value) =>
      value == null ? null : Duration(seconds: value as int);

  static T? _enum<T extends Enum>(List<T> values, Object? name) =>
      name == null ? null : values.byName(name as String);

  static Map<String, Object?> _body(LogEntry e) => switch (e) {
        KickSession() => {
            'endedAt': utc(e.endedAt),
            'count': e.count,
            'target': e.target,
            'limit': e.limit.inSeconds,
          },
        Contraction() => {'endedAt': utc(e.endedAt)},
        SupplementIntake() => {'type': e.type.name},
        Nursing() => {
            'left': e.left.inSeconds,
            'right': e.right.inSeconds,
            'lastSide': e.lastSide.name,
          },
        BottleFeed() => {'ml': e.ml, 'source': e.source.name},
        Pumping() => {
            'leftMl': e.leftMl,
            'rightMl': e.rightMl,
            'duration': e.duration?.inSeconds,
          },
        MilkBag() => {
            'ml': e.ml,
            'location': e.location.name,
            'expiresAt': utc(e.expiresAt),
            'thawed': e.thawed,
            'status': e.status.name,
            'closedAt': e.closedAt == null ? null : utc(e.closedAt!),
          },
        Diaper() => {
            'type': e.type.name,
            'color': e.color?.name,
            'consistency': e.consistency?.name,
          },
        KmcSession() => {'endedAt': utc(e.endedAt)},
        GrowthMeasurement() => {
            'weightGram': e.weightGram,
            'lengthCm': e.lengthCm,
            'headCm': e.headCm,
          },
        Immunization() => {'dose': e.dose.name, 'place': e.place},
        BasalTemperature() => {'celsius': e.celsius},
        TestResult() => {'test': e.test.name, 'result': e.result.name},
        SymptomNote() => {
            'symptoms': [for (final s in e.symptoms) s.name],
            'note': e.note,
          },
      };
}
