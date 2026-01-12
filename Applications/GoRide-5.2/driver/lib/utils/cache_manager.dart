import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Cache manager for storing and retrieving cached data
/// Helps improve performance by reducing API calls
class CacheManager {
  static CacheManager? _instance;
  static CacheManager get instance {
    _instance ??= CacheManager._();
    return _instance!;
  }

  CacheManager._();

  // Cache keys
  static const String _servicesCacheKey = 'cached_services';
  static const String _zonesCacheKey = 'cached_zones';
  static const String _driverProfileCacheKey = 'cached_driver_profile';
  static const String _settingsCacheKey = 'cached_settings';
  static const String _currencyCacheKey = 'cached_currency';
  static const String _languagesCacheKey = 'cached_languages';
  
  // Cache expiration duration (default: 5 minutes)
  static const Duration _defaultCacheExpiry = Duration(minutes: 5);

  /// Save data to cache with expiration
  Future<bool> saveToCache(String key, dynamic data, {Duration? expiry}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheData = {
        'data': data,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'expiry': (expiry ?? _defaultCacheExpiry).inMilliseconds,
      };
      final jsonString = jsonEncode(cacheData);
      return await prefs.setString(key, jsonString);
    } catch (e) {
      debugPrint('Error saving to cache: $e');
      return false;
    }
  }

  /// Get data from cache if not expired
  Future<dynamic> getFromCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(key);
      if (jsonString == null) return null;

      final cacheData = jsonDecode(jsonString) as Map<String, dynamic>;
      final timestamp = cacheData['timestamp'] as int;
      final expiry = cacheData['expiry'] as int;
      final now = DateTime.now().millisecondsSinceEpoch;

      // Check if cache is expired
      if (now - timestamp > expiry) {
        await prefs.remove(key); // Remove expired cache
        return null;
      }

      return cacheData['data'];
    } catch (e) {
      debugPrint('Error getting from cache: $e');
      return null;
    }
  }

  /// Clear specific cache
  Future<bool> clearCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(key);
    } catch (e) {
      debugPrint('Error clearing cache: $e');
      return false;
    }
  }

  /// Clear all cache
  Future<bool> clearAllCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_servicesCacheKey) &&
             await prefs.remove(_zonesCacheKey) &&
             await prefs.remove(_driverProfileCacheKey) &&
             await prefs.remove(_settingsCacheKey) &&
             await prefs.remove(_currencyCacheKey) &&
             await prefs.remove(_languagesCacheKey);
    } catch (e) {
      debugPrint('Error clearing all cache: $e');
      return false;
    }
  }

  /// Cache services
  Future<bool> cacheServices(List<dynamic> services) async {
    return await saveToCache(_servicesCacheKey, services, expiry: const Duration(minutes: 10));
  }

  /// Get cached services
  Future<List<dynamic>?> getCachedServices() async {
    return await getFromCache(_servicesCacheKey) as List<dynamic>?;
  }

  /// Cache zones
  Future<bool> cacheZones(List<dynamic> zones) async {
    return await saveToCache(_zonesCacheKey, zones, expiry: const Duration(minutes: 10));
  }

  /// Get cached zones
  Future<List<dynamic>?> getCachedZones() async {
    return await getFromCache(_zonesCacheKey) as List<dynamic>?;
  }

  /// Cache driver profile
  Future<bool> cacheDriverProfile(Map<String, dynamic> profile) async {
    return await saveToCache(_driverProfileCacheKey, profile, expiry: const Duration(minutes: 5));
  }

  /// Get cached driver profile
  Future<Map<String, dynamic>?> getCachedDriverProfile() async {
    return await getFromCache(_driverProfileCacheKey) as Map<String, dynamic>?;
  }

  /// Cache settings
  Future<bool> cacheSettings(Map<String, dynamic> settings) async {
    return await saveToCache(_settingsCacheKey, settings, expiry: const Duration(minutes: 15));
  }

  /// Get cached settings
  Future<Map<String, dynamic>?> getCachedSettings() async {
    return await getFromCache(_settingsCacheKey) as Map<String, dynamic>?;
  }

  /// Cache currency
  Future<bool> cacheCurrency(List<dynamic> currencies) async {
    return await saveToCache(_currencyCacheKey, currencies, expiry: const Duration(hours: 1));
  }

  /// Get cached currency
  Future<List<dynamic>?> getCachedCurrency() async {
    return await getFromCache(_currencyCacheKey) as List<dynamic>?;
  }

  /// Cache languages
  Future<bool> cacheLanguages(List<dynamic> languages) async {
    return await saveToCache(_languagesCacheKey, languages, expiry: const Duration(hours: 1));
  }

  /// Get cached languages
  Future<List<dynamic>?> getCachedLanguages() async {
    return await getFromCache(_languagesCacheKey) as List<dynamic>?;
  }
}










