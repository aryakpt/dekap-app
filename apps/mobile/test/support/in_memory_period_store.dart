import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/period_store.dart';
import 'package:dekap/core/storage/storage_exception.dart';

class InMemoryPeriodStore implements PeriodStore {
  InMemoryPeriodStore([Map<String, String?> initial = const {}])
      : _rows = {
          for (final MapEntry(:key, :value) in initial.entries)
            key: PeriodRow(startDate: key, endDate: value),
        };

  final Map<String, PeriodRow> _rows;
  bool failing = false;

  Map<String, String?> get dates =>
      {for (final r in readAll()) r.startDate: r.endDate};

  @override
  List<PeriodRow> readAll() =>
      _rows.values.toList()..sort((a, b) => a.startDate.compareTo(b.startDate));

  @override
  Future<void> apply(
      {List<PeriodRow> save = const [], List<String> delete = const []}) async {
    _check();
    delete.forEach(_rows.remove);
    for (final row in save) {
      _rows[row.startDate] = row;
    }
  }

  @override
  Future<void> clear() async {
    _check();
    _rows.clear();
  }

  void _check() {
    if (failing) throw const StorageException(StorageFailure.writeFailed);
  }
}
