import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:e_commerce_2/modules/auth/signin/models/profile_response.dart';
import 'package:e_commerce_2/utils/helpers/helper_function.dart';

/// SENSITIVE data only: tokens and the signed-in user's profile.

class LocalStorageHelper {
  LocalStorageHelper({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _accessToken = 'access_token';
  static const String _refreshToken = 'refresh_token';
  static const String _userProfile = 'user_profile';

  // ---- tokens
  Future<void> setTokens({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: _accessToken, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshToken, value: refreshToken);
    }
  }

  Future<String?> getAccessToken() => _read(_accessToken);
  Future<String?> getRefreshToken() => _read(_refreshToken);

  // ---- user profile
  Future<void> setUser(ProfileResponse user) =>
      _storage.write(key: _userProfile, value: jsonEncode(user.toJson()));

  Future<ProfileResponse?> getUser() async {
    final raw = await _read(_userProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return ProfileResponse.fromJson(jsonDecode(raw));
    } catch (e) {
      logItem(e, title: 'Saved profile could not be read');
      return null;
    }
  }

  // ---- logout
  Future<void> clearAll() => _storage.deleteAll();

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      logItem(e, title: 'Secure storage read failed');
      return null;
    }
  }

  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessToken, value: token);
  }
}