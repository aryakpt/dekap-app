import 'package:dekap/core/storage/document_store.dart';

class InMemoryDocumentStore implements DocumentStore {
  InMemoryDocumentStore([Map<String, Map<String, Object?>> initial = const {}])
      : _documents = {...initial};

  final Map<String, Map<String, Object?>> _documents;

  @override
  Map<String, Object?>? read(String key) => _documents[key];

  @override
  Future<void> write(String key, Map<String, Object?> json) async =>
      _documents[key] = json;

  @override
  Future<void> delete(String key) async => _documents.remove(key);
}
