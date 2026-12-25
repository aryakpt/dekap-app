import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';

abstract interface class LogbookRepository {
  List<LogEntry> getEntries();

  Future<void> apply(
      {List<LogEntry> save = const [], List<String> delete = const []});

  Map<LogKind, ActiveTimer> getTimers();

  Future<void> saveTimers(Map<LogKind, ActiveTimer> timers);

  Map<int, CareTargets> getTargets();

  Future<void> saveTargets(Map<int, CareTargets> targets);

  Set<String> getChecklist();

  Future<void> saveChecklist(Set<String> done);

  Future<void> clear();
}
