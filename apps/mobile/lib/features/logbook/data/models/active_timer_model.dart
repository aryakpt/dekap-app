import 'package:dekap/features/logbook/data/models/log_entry_model.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

abstract final class ActiveTimerModel {
  static Map<String, Object?> toJson(ActiveTimer t) => {
        'startedAt': LogEntryModel.utc(t.startedAt),
        ...switch (t) {
          KickTimer() => {'count': t.count},
          ContractionTimer() => const {},
          KmcTimer() => {'babies': t.babies},
          NursingTimer() => {
              'babies': t.babies,
              'side': t.side.name,
              'runningSince': t.runningSince == null
                  ? null
                  : LogEntryModel.utc(t.runningSince!),
              'left': t.left.inSeconds,
              'right': t.right.inSeconds,
            },
        },
      };

  static ActiveTimer? fromJson(String kind, Map<String, Object?> j) {
    final startedAt = LogEntryModel.local(j['startedAt']);
    List<int> babies() => (j['babies']! as List<Object?>).cast<int>();
    return switch (LogKind.values.asNameMap()[kind]) {
      LogKind.kick =>
        KickTimer(startedAt: startedAt, count: j['count']! as int),
      LogKind.contraction => ContractionTimer(startedAt: startedAt),
      LogKind.kmc => KmcTimer(startedAt: startedAt, babies: babies()),
      LogKind.nursing => NursingTimer(
          startedAt: startedAt,
          babies: babies(),
          side: BreastSide.values.byName(j['side']! as String),
          runningSince: j['runningSince'] == null
              ? null
              : LogEntryModel.local(j['runningSince']),
          left: LogEntryModel.seconds(j['left'])!,
          right: LogEntryModel.seconds(j['right'])!,
        ),
      _ => null,
    };
  }
}
