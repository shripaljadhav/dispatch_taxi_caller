/// Null Safety Helper
/// 
/// Provides utility functions for safe null handling in API responses
class NullSafetyHelper {
  /// Safely convert value to string, handling null
  static String? safeString(dynamic value) {
    if (value == null) return null;
    if (value is String) return value.isEmpty ? null : value;
    return value.toString();
  }

  /// Safely convert value to int, handling null
  static int? safeInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed;
    }
    if (value is double) return value.toInt();
    return null;
  }

  /// Safely convert value to double, handling null
  static double? safeDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      return parsed;
    }
    return null;
  }

  /// Safely convert value to bool, handling null
  static bool? safeBool(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value != 0;
    return null;
  }

  /// Safely get value from map with null check
  static T? safeGet<T>(Map<String, dynamic>? map, String key) {
    if (map == null) return null;
    final value = map[key];
    if (value == null) return null;
    try {
      return value as T?;
    } catch (e) {
      return null;
    }
  }

  /// Safely convert list, handling null
  static List<T> safeList<T>(dynamic value, T Function(dynamic) converter) {
    if (value == null) return [];
    if (value is List) {
      return value.map((item) {
        try {
          return converter(item);
        } catch (e) {
          return null;
        }
      }).whereType<T>().toList();
    }
    return [];
  }

  /// Safely convert map, handling null
  static Map<String, dynamic>? safeMap(dynamic value) {
    if (value == null) return null;
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  /// Check if value is not null and not empty
  static bool isNotNullOrEmpty(dynamic value) {
    if (value == null) return false;
    if (value is String) return value.isNotEmpty;
    if (value is List) return value.isNotEmpty;
    if (value is Map) return value.isNotEmpty;
    return true;
  }

  /// Get default value if null
  static T defaultIfNull<T>(T? value, T defaultValue) {
    return value ?? defaultValue;
  }
}


