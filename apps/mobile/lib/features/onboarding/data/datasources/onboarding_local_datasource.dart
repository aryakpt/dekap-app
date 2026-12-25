import 'package:dekap/core/storage/document_store.dart';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._store);

  static const storageKey = 'onboarding_profile_v1';

  final DocumentStore _store;

  Map<String, Object?>? read() => _store.read(storageKey);

  Future<void> write(Map<String, Object?> json) =>
      _store.write(storageKey, json);

  Future<void> delete() => _store.delete(storageKey);
}
