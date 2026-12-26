import 'dart:convert';
import 'dart:io';

import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/database_key_store.dart';
import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/encrypted_database.dart';
import 'package:dekap/core/storage/local_stores.dart';
import 'package:dekap/core/storage/log_store.dart';
import 'package:dekap/core/storage/period_store.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStorage {
  AppStorage({
    this.keyStore = const SecureDatabaseKeyStore(),
    this.directory = getApplicationSupportDirectory,
    this.legacyKeys = const ['onboarding_profile_v1'],
    this.onErase = const [],
  });

  static const fileName = 'dekap.db';

  final DatabaseKeyStore keyStore;
  final Future<Directory> Function() directory;
  final List<String> legacyKeys;

  /// Menghapus jejak di luar database, seperti notifikasi terjadwal
  /// dan salinan PDF.
  final List<Future<void> Function()> onErase;

  AppDatabase? _db;

  Future<LocalStores> open() async {
    await close();
    final file = await _file();
    final db = await openEncryptedDatabase(file, await _key(file));
    try {
      await _migrateLegacy(db);
      final stores = LocalStores(
        documents: await DriftDocumentStore.load(db),
        periods: await DriftPeriodStore.load(db),
        logs: await DriftLogStore.load(db),
      );
      _db = db;
      return stores;
    } on StorageException {
      await db.close();
      rethrow;
    } catch (_) {
      await db.close();
      throw const StorageException(StorageFailure.databaseUnreadable);
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  /// Tiap langkah tetap dijalankan walau langkah lain gagal. File utama dihapus
  /// terakhir supaya penghapusan yang terputus terdeteksi saat dibuka lagi.
  Future<void> eraseEverything() async {
    var failed = false;
    for (final step in [
      close,
      ...onErase,
      _eraseLegacy,
      _eraseKey,
      _eraseFiles
    ]) {
      try {
        await step();
      } catch (_) {
        failed = true;
      }
    }
    if (failed) throw const StorageException(StorageFailure.eraseFailed);
  }

  Future<void> _eraseLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in legacyKeys) {
      if (!await prefs.remove(key)) {
        throw const StorageException(StorageFailure.eraseFailed);
      }
    }
  }

  Future<void> _eraseKey() async {
    await keyStore.delete();
    if (await keyStore.read() != null) {
      throw const StorageException(StorageFailure.eraseFailed);
    }
  }

  Future<void> _eraseFiles() async {
    final path = (await _file()).path;
    for (final suffix in ['-wal', '-shm', '-journal', '']) {
      final file = File('$path$suffix');
      if (await file.exists()) await file.delete();
    }
  }

  Future<File> _file() async {
    final dir = await directory();
    await dir.create(recursive: true);
    return File('${dir.path}/$fileName');
  }

  Future<String> _key(File file) async {
    final existing = await keyStore.read();
    if (existing != null) return existing;
    if (await file.exists()) {
      throw const StorageException(StorageFailure.keyMissing);
    }
    return keyStore.create();
  }

  Future<void> _migrateLegacy(AppDatabase db) async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in legacyKeys) {
      final body = prefs.getString(key);
      if (body == null) continue;
      try {
        final stored = db.select(db.documents)..where((d) => d.key.equals(key));
        if (await stored.getSingleOrNull() == null) {
          jsonDecode(body) as Map<String, Object?>;
          await db.into(db.documents).insert(DocumentRow(key: key, body: body));
          if ((await stored.getSingle()).body != body) {
            throw const StorageException(StorageFailure.migrationFailed);
          }
        }
        if (!await prefs.remove(key)) {
          throw const StorageException(StorageFailure.migrationFailed);
        }
      } catch (_) {
        throw const StorageException(StorageFailure.migrationFailed);
      }
    }
  }
}
