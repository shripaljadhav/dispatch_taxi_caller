import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:osm_nominatim/osm_nominatim.dart';

/// Helper class to make Nominatim API calls with proper User-Agent header
/// Nominatim API requires User-Agent header, otherwise returns HTML error page
class NominatimHelper {
  static const String _userAgent = 'UnitedCab/1.0 (Flutter App; contact: admin@unitedcabs.com)';
  static const String _host = 'nominatim.openstreetmap.org';

  /// Reverse geocode coordinates to address with proper headers
  static Future<Place> reverseSearch({
    required double lat,
    required double lon,
    bool addressDetails = true,
    bool extraTags = true,
    bool nameDetails = true,
    int zoom = 14,
  }) async {
    try {
      final uri = Uri.https(
        _host,
        '/reverse',
        {
          'format': 'jsonv2',
          'lat': lat.toString(),
          'lon': lon.toString(),
          'zoom': zoom.toString(),
          if (addressDetails) 'addressdetails': '1',
          if (extraTags) 'extratags': '1',
          if (nameDetails) 'namedetails': '1',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': _userAgent,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseBody = response.body.trim();
        
        // Check if response is HTML (error page)
        if (responseBody.startsWith('<html>') || responseBody.startsWith('<!DOCTYPE')) {
          throw Exception('Nominatim returned HTML instead of JSON. Check User-Agent header.');
        }
        
        final data = json.decode(responseBody) as Map<String, dynamic>;
        
        if (data['error'] != null) {
          throw Exception(data['error']);
        }
        
        return Place.fromJson(data);
      } else {
        final responseBody = response.body.trim();
        if (responseBody.startsWith('<html>') || responseBody.startsWith('<!DOCTYPE')) {
          throw Exception('Nominatim returned HTML error page (status ${response.statusCode}). User-Agent header may be missing.');
        }
        throw Exception('Nominatim API returned status ${response.statusCode}: ${responseBody.substring(0, responseBody.length > 200 ? 200 : responseBody.length)}');
      }
    } catch (e) {
      // If direct HTTP call fails, try the package method as fallback
      // (though it will likely fail too without User-Agent)
      try {
        return await Nominatim.reverseSearch(
          lat: lat,
          lon: lon,
          zoom: zoom,
          addressDetails: addressDetails,
          extraTags: extraTags,
          nameDetails: nameDetails,
        );
      } catch (fallbackError) {
        // Re-throw the original error with more context
        throw Exception('Nominatim reverse search failed: $e (fallback also failed: $fallbackError)');
      }
    }
  }

  /// Search for places by query with proper headers
  static Future<List<Place>> search({
    required String query,
    int limit = 10,
    bool addressDetails = true,
  }) async {
    try {
      final uri = Uri.https(
        _host,
        '/search',
        {
          'format': 'jsonv2',
          'q': query,
          'limit': limit.toString(),
          if (addressDetails) 'addressdetails': '1',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': _userAgent,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final responseBody = response.body.trim();
        
        // Check if response is HTML (error page)
        if (responseBody.startsWith('<html>') || responseBody.startsWith('<!DOCTYPE')) {
          throw Exception('Nominatim returned HTML instead of JSON. Check User-Agent header.');
        }
        
        final data = json.decode(responseBody) as List<dynamic>;
        return data.map<Place>((p) => Place.fromJson(p as Map<String, dynamic>)).toList();
      } else {
        final responseBody = response.body.trim();
        if (responseBody.startsWith('<html>') || responseBody.startsWith('<!DOCTYPE')) {
          throw Exception('Nominatim returned HTML error page (status ${response.statusCode}). User-Agent header may be missing.');
        }
        throw Exception('Nominatim API returned status ${response.statusCode}: ${responseBody.substring(0, responseBody.length > 200 ? 200 : responseBody.length)}');
      }
    } catch (e) {
      throw Exception('Nominatim search failed: $e');
    }
  }
}

