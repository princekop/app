import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user_model.dart';

class StorageService {
  late SharedPreferences _prefs;
  late Box _secureBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _secureBox = await Hive.openBox('secure_storage');
    _prefs = await SharedPreferences.getInstance();
  }

  // Token management
  Future<void> saveToken(String token) async {
    await _secureBox.put(AppConfig.tokenKey, token);
  }

  Future<String?> getToken() async {
    return _secureBox.get(AppConfig.tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _secureBox.put(AppConfig.refreshTokenKey, token);
  }

  Future<String?> getRefreshToken() async {
    return _secureBox.get(AppConfig.refreshTokenKey);
  }

  Future<void> clearTokens() async {
    await _secureBox.delete(AppConfig.tokenKey);
    await _secureBox.delete(AppConfig.refreshTokenKey);
  }

  // User data
  Future<void> saveUser(UserModel user) async {
    final userJson = jsonEncode(user.toJson());
    await _prefs.setString(AppConfig.userKey, userJson);
  }

  Future<UserModel?> getUser() async {
    final userJson = _prefs.getString(AppConfig.userKey);
    if (userJson != null) {
      try {
        return UserModel.fromJson(jsonDecode(userJson));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  Future<void> clearUser() async {
    await _prefs.remove(AppConfig.userKey);
  }

  // Theme
  Future<void> saveTheme(String theme) async {
    await _prefs.setString(AppConfig.themeKey, theme);
  }

  Future<String?> getTheme() async {
    return _prefs.getString(AppConfig.themeKey);
  }

  // Wallpaper
  Future<void> saveWallpaper(String wallpaper) async {
    await _prefs.setString(AppConfig.wallpaperKey, wallpaper);
  }

  Future<String?> getWallpaper() async {
    return _prefs.getString(AppConfig.wallpaperKey);
  }

  // Encryption keys
  Future<void> savePrivateKey(String key) async {
    await _secureBox.put('private_key', key);
  }

  Future<String?> getPrivateKey() async {
    return _secureBox.get('private_key');
  }

  Future<void> saveIdentityKey(String key) async {
    await _secureBox.put('identity_key', key);
  }

  Future<String?> getIdentityKey() async {
    return _secureBox.get('identity_key');
  }

  // Clear all data
  Future<void> clearAll() async {
    await clearTokens();
    await clearUser();
    await _prefs.clear();
    await _secureBox.clear();
  }

  // Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}

// Provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Initialized storage provider
final initializedStorageProvider = FutureProvider<StorageService>((ref) async {
  final storage = ref.read(storageServiceProvider);
  await storage.init();
  return storage;
});
