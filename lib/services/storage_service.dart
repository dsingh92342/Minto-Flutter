import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/activity_data.dart';

class StorageService {
  static const String _historyKey = 'activity_history';
  static const String _profileKey = 'user_profile';

  Future<void> saveHistory(List<ActivityData> history) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> encoded = history.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_historyKey, encoded);
  }

  Future<List<ActivityData>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? encoded = prefs.getStringList(_historyKey);
    if (encoded == null) return [];
    return encoded.map((e) => ActivityData.fromJson(jsonDecode(e))).toList();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<UserProfile?> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? encoded = prefs.getString(_profileKey);
    if (encoded == null) return null;
    return UserProfile.fromJson(jsonDecode(encoded));
  }
}
