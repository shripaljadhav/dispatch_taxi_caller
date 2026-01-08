import 'dart:async';
import 'dart:developer';

import 'package:customer/constant/constant.dart';
import 'package:customer/utils/nominatim_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:get/get.dart';
import 'package:osm_nominatim/osm_nominatim.dart' as nominatim;

class OsmSearchPlaceController extends GetxController {
  Rx<TextEditingController> searchTxtController = TextEditingController().obs;
  RxList<SearchInfo> suggestionsList = <SearchInfo>[].obs;
  
  Timer? _debounceTimer;
  static const int _minQueryLength = 3; // Minimum characters before searching
  static const Duration _debounceDelay = Duration(milliseconds: 500); // Wait 500ms after user stops typing

  @override
  void onInit() {
    super.onInit();
    searchTxtController.value.addListener(() {
      _onChanged();
    });
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    searchTxtController.value.dispose();
    super.onClose();
  }

  _onChanged() {
    // Cancel previous timer if it exists
    _debounceTimer?.cancel();
    
    final query = searchTxtController.value.text.trim();
    
    // Clear suggestions if query is too short
    if (query.length < _minQueryLength) {
      suggestionsList.value = [];
      return;
    }
    
    // Debounce: wait for user to stop typing
    _debounceTimer = Timer(_debounceDelay, () {
      fetchAddress(query);
    });
  }

  fetchAddress(String text) async {
    final query = text.trim();
    
    // Validate minimum length
    if (query.length < _minQueryLength) {
      log(":: fetchAddress :: Query too short: '$query' (minimum $_minQueryLength characters)");
      suggestionsList.value = [];
      return;
    }
    
    log(":: fetchAddress :: Searching for: '$query'");
    
    try {
      // Use NominatimHelper instead of addressSuggestion (which uses Photon API)
      List<nominatim.Place> places = await NominatimHelper.search(
        query: query,
        limit: 10,
        addressDetails: true,
      );
      
      log(":: fetchAddress :: Found ${places.length} results from Nominatim");
      
      // Convert Place to SearchInfo format
      List<SearchInfo> results = places.map((place) {
        // Create GeoPoint from place coordinates
        GeoPoint point = GeoPoint(
          latitude: place.lat,
          longitude: place.lon,
        );
        
        // Create Address object from place.address
        Address? address;
        final placeAddress = place.address;
        if (placeAddress != null) {
          address = Address(
            country: placeAddress['country']?.toString(),
            city: placeAddress['city']?.toString() ?? 
                  placeAddress['town']?.toString() ?? 
                  placeAddress['village']?.toString(),
            state: placeAddress['state']?.toString(),
            street: placeAddress['road']?.toString(),
            postcode: placeAddress['postcode']?.toString(),
            housenumber: placeAddress['house_number']?.toString(),
            name: place.displayName,
          );
        } else {
          // Create address with just the display name if no address details
          address = Address(
            name: place.displayName,
          );
        }
        
        // Create SearchInfo from Place data
        return SearchInfo(
          point: point,
          address: address,
        );
      }).toList();
      
      log(":: fetchAddress :: Converted to ${results.length} SearchInfo results");
      
      final filteredResults = results.where((place) {
        String? country = place.address?.country?.toLowerCase();
        String addressString = place.address.toString().toLowerCase();

        if (Constant.regionCountry.toLowerCase() == "all") {
          return true;
        }
        return country == Constant.regionCountry.toLowerCase() ||
            addressString.contains(Constant.regionCountry.toLowerCase());
      }).toList();
      
      suggestionsList.value = filteredResults;
      log(":: fetchAddress :: Filtered to ${filteredResults.length} results");
    } catch (e) {
      log(":: fetchAddress :: Error: $e");
      // Clear suggestions on error
      suggestionsList.value = [];
      
      // Log more details for debugging
      if (e.toString().contains('400')) {
        log(":: fetchAddress :: 400 Bad Request - Query might be invalid or API requirements not met");
      }
      
      // Try fallback to original addressSuggestion if Nominatim fails
      try {
        log(":: fetchAddress :: Trying fallback to Photon API...");
        List<SearchInfo> fallbackResults = await addressSuggestion(query);
        final filteredFallback = fallbackResults.where((place) {
          String? country = place.address?.country?.toLowerCase();
          String addressString = place.address.toString().toLowerCase();

          if (Constant.regionCountry.toLowerCase() == "all") {
            return true;
          }
          return country == Constant.regionCountry.toLowerCase() ||
              addressString.contains(Constant.regionCountry.toLowerCase());
        }).toList();
        suggestionsList.value = filteredFallback;
        log(":: fetchAddress :: Fallback successful, found ${filteredFallback.length} results");
      } catch (fallbackError) {
        log(":: fetchAddress :: Fallback also failed: $fallbackError");
      }
    }
  }
}
