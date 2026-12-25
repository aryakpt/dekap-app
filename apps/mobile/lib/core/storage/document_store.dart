import 'dart:convert';

import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/storage_exception.dart';

abstract interface class DocumentStore {
  Map<String, Object?>? read(String key);

  Future<void> write(String key, Map<String, Object?> json);

  Future<void> delete(String key);
}

class DriftDocumentStore implements DocumentStore {
  DriftDocumentStore._(this._db, this._cache);

  static Future<DriftDocumentStore> load(AppDatabase db) async {
    final rows = await db.select(db.documents).get();
    return DriftDocumentStore._(db, {for (final r in rows) r.key: r.body});
  }

  final AppDatabase _db;
  final Map<String, String> _cache;

  @override
  Map<String, Object?>? read(String key) {
    final body = _cache[key];
    return body == null ? null : jsonDecode(body) as Map<String, Object?>;
  }

  @override
  Future<void> write(String key, Map<String, Object?> json) async {
    final body = jsonEncode(json);
    await _guard(() => _db
        .into(_db.documents)
        .insertOnConflictUpdate(DocumentRow(key: key, body: body)));
    _cache[key] = body;
  }

  @override
  Future<void> delete(String key) async {
    await _guard(() =>
        (_db.delete(_db.documents)..where((d) => d.key.equals(key))).go());
    _cache.remove(key);
  }

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (_) {
      throw const StorageException(StorageFailure.writeFailed);
    }
  }
}
