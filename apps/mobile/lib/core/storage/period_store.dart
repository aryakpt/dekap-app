import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/storage_exception.dart';

abstract interface class PeriodStore {
  List<PeriodRow> readAll();

  Future<void> apply(
      {List<PeriodRow> save = const [], List<String> delete = const []});

  Future<void> clear();
}

class DriftPeriodStore implements PeriodStore {
  DriftPeriodStore._(this._db, this._cache);

  static Future<DriftPeriodStore> load(AppDatabase db) async {
    final rows = await db.select(db.periods).get();
    return DriftPeriodStore._(db, {for (final r in rows) r.startDate: r});
  }

  final AppDatabase _db;
  final Map<String, PeriodRow> _cache;

  @override
  List<PeriodRow> readAll() => _cache.values.toList()
    ..sort((a, b) => a.startDate.compareTo(b.startDate));

  @override
  Future<void> apply(
      {List<PeriodRow> save = const [], List<String> delete = const []}) async {
    await _guard(() => _db.transaction(() async {
          await (_db.delete(_db.periods)
                ..where((p) => p.startDate.isIn(delete)))
              .go();
          for (final row in save) {
            await _db.into(_db.periods).insertOnConflictUpdate(row);
          }
        }));
    delete.forEach(_cache.remove);
    for (final row in save) {
      _cache[row.startDate] = row;
    }
  }

  @override
  Future<void> clear() async {
    await _guard(() => _db.delete(_db.periods).go());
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
