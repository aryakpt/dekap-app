import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/log_store.dart';
import 'package:dekap/features/logbook/data/models/active_timer_model.dart';
import 'package:dekap/features/logbook/data/models/log_entry_model.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/repositories/logbook_repository.dart';

class LogbookRepositoryImpl implements LogbookRepository {
  const LogbookRepositoryImpl(this._logs, this._documents);

  static const timersKey = 'active_timers_v1';
  static const targetsKey = 'care_targets_v1';
  static const checklistKey = 'promil_checklist_v1';

  final LogStore _logs;
  final DocumentStore _documents;

  @override
  List<LogEntry> getEntries() => [
        for (final row in _logs.readAll())
          if (LogEntryModel.fromRow(row) case final entry?) entry
      ]..sort((a, b) => b.at.compareTo(a.at));

  @override
  Future<void> apply(
          {List<LogEntry> save = const [], List<String> delete = const []}) =>
      _logs.apply(save: save.map(LogEntryModel.toRow).toList(), delete: delete);

  @override
  Map<LogKind, ActiveTimer> getTimers() => {
        for (final MapEntry(:key, :value)
            in (_documents.read(timersKey) ?? const {}).entries)
          if (ActiveTimerModel.fromJson(key, value! as Map<String, Object?>)
              case final timer?)
            timer.kind: timer,
      };

  @override
  Future<void> saveTimers(Map<LogKind, ActiveTimer> timers) => _documents.write(
      timersKey,
      {for (final t in timers.values) t.kind.name: ActiveTimerModel.toJson(t)});

  @override
  Map<int, CareTargets> getTargets() => {
        for (final MapEntry(:key, :value)
            in (_documents.read(targetsKey) ?? const {}).entries)
          int.parse(key): _targets(value! as Map<String, Object?>),
      };

  @override
  Future<void> saveTargets(Map<int, CareTargets> targets) =>
      _documents.write(targetsKey, {
        for (final MapEntry(:key, :value) in targets.entries)
          '$key': {
            'kmcMinutes': value.kmc?.inMinutes,
            'milkMlPerDay': value.milkMlPerDay,
            'milkMlPerKg': value.milkMlPerKg,
          }
      });

  @override
  Set<String> getChecklist() => {
        ...(_documents.read(checklistKey)?['done'] as List<Object?>? ??
                const [])
            .cast<String>()
      };

  @override
  Future<void> saveChecklist(Set<String> done) =>
      _documents.write(checklistKey, {'done': done.toList()});

  @override
  Future<void> clear() async {
    await _logs.clear();
    for (final key in [timersKey, targetsKey, checklistKey]) {
      await _documents.delete(key);
    }
  }

  static CareTargets _targets(Map<String, Object?> j) {
    final kmc = j['kmcMinutes'] as int?;
    return CareTargets(
      kmc: kmc == null ? null : Duration(minutes: kmc),
      milkMlPerDay: j['milkMlPerDay'] as int?,
      milkMlPerKg: j['milkMlPerKg'] as int?,
    );
  }
}
