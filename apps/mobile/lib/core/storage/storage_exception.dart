enum StorageFailure {
  cipherUnavailable,
  keyUnavailable,
  keyMissing,
  databaseUnreadable,
  migrationFailed,
  writeFailed,
  eraseFailed,
}

/// Sengaja tidak membawa error asli: pesan SQLite bisa memuat kunci dan isi data.
class StorageException implements Exception {
  const StorageException(this.failure);

  final StorageFailure failure;

  @override
  String toString() => 'StorageException(${failure.name})';
}
