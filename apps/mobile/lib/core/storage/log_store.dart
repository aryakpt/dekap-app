import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/storage_exception.dart';

abstract interface class LogStore {
  List<LogRow> readAll();

  Future<void> apply(
      {List<LogRow> save = const [], List<String> delete = const []});

  Future<void> clear();
}

class DriftLogStore implements LogStore {
  DriftLogStore._(this._db, this._cache);

  static Future<DriftLogStore> load(AppDatabase db) async {
    final rows = await db.select(db.logs).get();
    return DriftLogStore._(db, {for (final r in rows) r.id: r});
  }

  final AppDatabase _db;
  final Map<String, LogRow> _cache;

  @override
  List<LogRow> readAll() => _cache.values.toList();

  @override
  Future<void> apply(
      {List<LogRow> save = const [], List<String> delete = const []}) async {
    await _guard(() => _db.transaction(() async {
          await (_db.delete(_db.logs)..where((l) => l.id.isIn(delete))).go();
          for (final row in save) {
            await _db.into(_db.logs).insertOnConflictUpdate(row);
          }
        }));
    delete.forEach(_cache.remove);
    for (final row in save) {
      _cache[row.id] = row;
    }
  }

  @override
  Future<void> clear() async {
    await _guard(() => _db.delete(_db.logs).go());
    _cache.clear();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      throw const StorageException(StorageFailure.writeFailed);
    }
  }
}
