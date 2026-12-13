import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/user_model.dart';
import '../../data/models/property_model.dart';
import '../../data/models/complaint_model.dart';
import '../../data/models/verification_request_model.dart';

class StorageService {
  static const String keyUser = 'current_user';
  static const String keyAllUsers = 'all_users_cache';
  static const String keyProperties = 'properties_cache';
  static const String keyVerificationRequests = 'verification_requests_cache';
  static const String keyReports = 'property_reports_cache';
  static const String keyTheme = 'app_theme';
  static const String keyFavorites = 'saved_favorites';
  static const String keyCompare = 'compare_property_ids';
  static const String keySupabaseUrl = 'supabase_url';
  static const String keySupabaseAnonKey = 'supabase_anon_key';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  // User session
  UserModel? getUser() {
    final jsonStr = _prefs.getString(keyUser);
    if (jsonStr == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(jsonStr));
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(keyUser, jsonEncode(user.toJson()));
  }

  Future<void> clearUser() async {
    await _prefs.remove(keyUser);
  }

  // Cached Users
  List<UserModel>? getAllUsers() {
    final jsonStr = _prefs.getString(keyAllUsers);
    if (jsonStr == null) return null;
    try {
      final list = jsonDecode(jsonStr) as List;
      return list.map((e) => UserModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveAllUsers(List<UserModel> users) async {
    await _prefs.setString(keyAllUsers, jsonEncode(users.map((u) => u.toJson()).toList()));
  }

  // Cached Properties (persists user additions & admin removals across restarts)
  List<PropertyModel>? getProperties() {
    final jsonStr = _prefs.getString(keyProperties);
    if (jsonStr == null) return null;
    try {
      final list = jsonDecode(jsonStr) as List;
      return list.map((e) => PropertyModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProperties(List<PropertyModel> properties) async {
    await _prefs.setString(keyProperties, jsonEncode(properties.map((p) => p.toJson()).toList()));
  }

  // Verification Requests
  List<VerificationRequestModel>? getVerificationRequests() {
    final jsonStr = _prefs.getString(keyVerificationRequests);
    if (jsonStr == null) return null;
    try {
      final list = jsonDecode(jsonStr) as List;
      return list
          .map((e) => VerificationRequestModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveVerificationRequests(List<VerificationRequestModel> requests) async {
    await _prefs.setString(
      keyVerificationRequests,
      jsonEncode(requests.map((r) => r.toJson()).toList()),
    );
  }

  // Property Reports / Complaints
  List<ComplaintModel>? getReports() {
    final jsonStr = _prefs.getString(keyReports);
    if (jsonStr == null) return null;
    try {
      final list = jsonDecode(jsonStr) as List;
      return list.map((e) => ComplaintModel.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> saveReports(List<ComplaintModel> reports) async {
    await _prefs.setString(keyReports, jsonEncode(reports.map((r) => r.toJson()).toList()));
  }

  // Theme mode
  String? getThemeMode() => _prefs.getString(keyTheme);
  Future<void> setThemeMode(String mode) => _prefs.setString(keyTheme, mode);

  // Favorites
  List<String> getFavorites() => _prefs.getStringList(keyFavorites) ?? [];
  Future<void> saveFavorites(List<String> ids) => _prefs.setStringList(keyFavorites, ids);

  // Compare properties
  List<String> getCompareIds() => _prefs.getStringList(keyCompare) ?? [];
  Future<void> saveCompareIds(List<String> ids) => _prefs.setStringList(keyCompare, ids);

  // Supabase custom configuration
  String? getSupabaseUrl() => _prefs.getString(keySupabaseUrl);
  String? getSupabaseAnonKey() => _prefs.getString(keySupabaseAnonKey);
  Future<void> saveSupabaseConfig(String url, String anonKey) async {
    await _prefs.setString(keySupabaseUrl, url);
    await _prefs.setString(keySupabaseAnonKey, anonKey);
  }
}
