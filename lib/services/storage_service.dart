import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

/// Mirrors React Native AsyncStorage key `userData` for persistent auth/guest session.
class StorageService {
  static const String userDataKey = 'userData';

  final SharedPreferences? _injectedPrefs;

  StorageService([this._injectedPrefs]);

  Future<SharedPreferences> get _prefs async =>
      _injectedPrefs ?? await SharedPreferences.getInstance();

  Future<UserModel?> getUserData() async {
    final prefs = await _prefs;
    final raw = prefs.getString(userDataKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserModel.fromMap(decoded);
      }
      if (decoded is Map) {
        return UserModel.fromMap(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return null;
  }

  Future<void> saveUserData(UserModel user) async {
    final prefs = await _prefs;
    await prefs.setString(userDataKey, jsonEncode(user.toMap()));
  }

  Future<void> clearUserData() async {
    final prefs = await _prefs;
    await prefs.remove(userDataKey);
  }
}
