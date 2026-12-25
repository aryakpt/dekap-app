import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/log_store.dart';
import 'package:dekap/core/storage/storage_exception.dart';

class InMemoryLogStore implements LogStore {
  final Map<String, LogRow> _rows = {};
  bool failing = false;

  @override
  List<LogRow> readAll() => _rows.values.toList();

  @override
  Future<void> apply(
      {List<LogRow> save = const [], List<String> delete = const []}) async {
    _check();
    delete.forEach(_rows.remove);
    for (final row in save) {
      _rows[row.id] = row;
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
