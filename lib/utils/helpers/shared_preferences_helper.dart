import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// NON-SENSITIVE data only: cart, cached API responses, simple settings.
/// Stored in plain text. Never put tokens, passwords or the profile here.
class PreferencesHelper {
  PreferencesHelper._(this._prefs);

  final SharedPreferencesWithCache _prefs;

  // Every key this app uses. Adding a key? Add it here too, or reads return null.
  static const String cartKey = 'cart_items';
  static const String productsCacheKey = 'cache_products';
  static const String categoriesCacheKey = 'cache_categories';
  static const String ordersKey = 'orders';
  static const Set<String> _allKeys = {cartKey, ordersKey, productsCacheKey, categoriesCacheKey};

  /// Call once in main() before runApp.
  static Future<PreferencesHelper> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(allowList: _allKeys),
    );
    return PreferencesHelper._(prefs);
  }

  // ---------------- cart ----------------
  List<Map<String, dynamic>> readCart() {
    final raw = _prefs.getString(cartKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveCart(List<Map<String, dynamic>> items) =>
      _prefs.setString(cartKey, jsonEncode(items));

  Future<void> clearCart() => _prefs.remove(cartKey);

  // ---------------- orders ----------------
  List<Map<String, dynamic>> readOrders() {
    final raw = _prefs.getString(ordersKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
  }

  Future<void> saveOrders(List<Map<String, dynamic>> orders) =>
      _prefs.setString(ordersKey, jsonEncode(orders));

  // ---------------- cache with a timestamp ----------------
  Future<void> writeCache(String key, Object? json) => _prefs.setString(
    key,
    jsonEncode({'savedAt': DateTime.now().millisecondsSinceEpoch, 'data': json}),
  );

  /// Returns the cached JSON, or null if there is none or it is older than [maxAge].
  /// Leave [maxAge] null to accept any age (used as an offline fallback).
  dynamic readCache(String key, {Duration? maxAge}) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final entry = jsonDecode(raw) as Map<String, dynamic>;
    final savedAt = DateTime.fromMillisecondsSinceEpoch(entry['savedAt'] as int);
    if (maxAge != null && DateTime.now().difference(savedAt) > maxAge) return null;
    return entry['data'];
  }

  Future<void> clearCache() async {
    await _prefs.remove(productsCacheKey);
    await _prefs.remove(categoriesCacheKey);
  }
}