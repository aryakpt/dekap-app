import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class OnboardingLocalDataSource {
  OnboardingLocalDataSource(this._prefs);

  static const storageKey = 'onboarding_profile_v1';

  final SharedPreferences _prefs;

  Map<String, Object?>? read() {
    final raw = _prefs.getString(storageKey);
    return raw == null ? null : jsonDecode(raw) as Map<String, Object?>;
  }

  Future<void> write(Map<String, Object?> json) =>
      _prefs.setString(storageKey, jsonEncode(json));

  Future<void> delete() => _prefs.remove(storageKey);
}
