import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/storage_exception.dart';

class InMemoryDocumentStore implements DocumentStore {
  InMemoryDocumentStore([Map<String, Map<String, Object?>> initial = const {}])
      : _documents = {...initial};

  final Map<String, Map<String, Object?>> _documents;
  bool failing = false;

  @override
  Map<String, Object?>? read(String key) => _documents[key];

  @override
  Future<void> write(String key, Map<String, Object?> json) async {
    _check();
    _documents[key] = json;
  }

  @override
  Future<void> delete(String key) async {
    _check();
    _documents.remove(key);
  }

  void _check() {
    if (failing) throw const StorageException(StorageFailure.writeFailed);
  }
}
