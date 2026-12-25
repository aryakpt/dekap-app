import 'dart:io';

import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:drift/native.dart';

final _hexKey = RegExp(r'^[0-9a-f]{64}$');

bool isValidDatabaseKey(String key) => _hexKey.hasMatch(key);

Future<AppDatabase> openEncryptedDatabase(File file, String key) async {
  if (!isValidDatabaseKey(key)) {
    throw const StorageException(StorageFailure.keyUnavailable);
  }
  final db = AppDatabase(_executor(file, key));
  try {
    // Drift membuka file secara lazy; query ini memaksa kunci diuji sekarang.
    final cipher = await db.customSelect('pragma cipher').get();
    if (cipher.isEmpty) {
      throw const StorageException(StorageFailure.cipherUnavailable);
    }
    return db;
  } on StorageException {
    await _closeQuietly(db);
    rethrow;
  } catch (_) {
    await _closeQuietly(db);
    throw const StorageException(StorageFailure.databaseUnreadable);
  }
}

NativeDatabase _executor(File file, String key) => NativeDatabase(
      file,
      setup: (raw) {
        if (raw.select('pragma cipher').isEmpty) {
          throw const StorageException(StorageFailure.cipherUnavailable);
        }
        raw
          ..execute("pragma cipher = 'sqlcipher'")
          ..execute('pragma legacy = 4')
          ..execute("pragma key = 'x''$key'''")
          ..execute('pragma temp_store = memory')
          ..execute('pragma secure_delete = on')
          ..select('select count(*) from sqlite_master');
      },
    );

Future<void> _closeQuietly(AppDatabase db) async {
  try {
    await db.close();
  } catch (_) {}
}
