import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Write/delete storage class handling safe JSON serialization into
/// [SharedPreferences].
class StorageWriter {
  const StorageWriter(this._prefs);

  final SharedPreferences _prefs;

  Future<bool> setThemeMode(ThemeMode mode) =>
      _prefs.setString(StorageKeys.themeMode, mode.name);

  Future<bool> setUsername(String username) =>
      _prefs.setString(StorageKeys.username, username);

  Future<bool> writeJsonMap(String key, Map<String, dynamic> value) async {
    try {
      return await _prefs.setString(key, jsonEncode(value));
    } on JsonUnsupportedObjectError {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> writeJsonList(String key, List<dynamic> value) async {
    try {
      return await _prefs.setString(key, jsonEncode(value));
    } on JsonUnsupportedObjectError {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> removeKey(String key) => _prefs.remove(key);
}
