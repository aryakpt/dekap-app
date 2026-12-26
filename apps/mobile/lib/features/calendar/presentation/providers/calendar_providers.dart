import 'package:dekap/features/calendar/domain/usecases/day_logs.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final logsByDayProvider = Provider<Map<DateTime, List<LogEntry>>>(
    (ref) => logsByDay(ref.watch(activeLogsProvider)));
