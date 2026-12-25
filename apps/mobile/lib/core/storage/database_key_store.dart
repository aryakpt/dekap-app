import 'dart:math';

import 'package:dekap/core/storage/storage_exception.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class DatabaseKeyStore {
  Future<String?> read();

  Future<String> create();

  Future<void> delete();
}

class SecureDatabaseKeyStore implements DatabaseKeyStore {
  const SecureDatabaseKeyStore([this._storage = _defaultStorage]);

  static const storageKey = 'database_key_v1';

  // resetOnError bawaan akan menghapus kunci saat error, dan data ikut hilang.
  static const _defaultStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device),
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _guard(() => _storage.read(key: storageKey));

  @override
  Future<String> create() => _guard(() async {
        final key = generateDatabaseKey();
        await _storage.write(key: storageKey, value: key);
        if (await _storage.read(key: storageKey) != key) {
          throw const StorageException(StorageFailure.keyUnavailable);
        }
        return key;
      });

  @override
  Future<void> delete() => _guard(() => _storage.delete(key: storageKey));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (_) {
      throw const StorageException(StorageFailure.keyUnavailable);
    }
  }
}

String generateDatabaseKey() {
  final random = Random.secure();
  return List.generate(
      32, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
