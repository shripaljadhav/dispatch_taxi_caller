import 'package:customer/controller/home_controller.dart';
import 'package:customer/controller/saved_addresses_controller.dart';
import 'package:customer/controller/osm_search_place_controller.dart';
import 'package:customer/model/favorite_location_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/utils/utils.dart';
import 'package:customer/widget/osm_map_search_place.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:osm_nominatim/osm_nominatim.dart';
import 'package:customer/utils/nominatim_helper.dart';
import 'package:provider/provider.dart';

class LocationPicker extends StatefulWidget {
  const LocationPicker({super.key});

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  GeoPoint? selectedLocation;
  late MapController mapController;
  Place? place;
  TextEditingController textController = TextEditingController();
  List<GeoPoint> _markers = [];
  bool showMap = false;
  late final HomeController homeController;
  final SavedAddressesController savedAddressesController = Get.put(SavedAddressesController());
  final OsmSearchPlaceController searchController = Get.put(OsmSearchPlaceController());
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    mapController = MapController(
      initMapWithUserPosition: const UserTrackingOption(enableTracking: false, unFollowUser: true),
    );
    // Try to find HomeController, if not found, create a new one
    try {
      homeController = Get.find<HomeController>();
    } catch (e) {
      homeController = Get.put(HomeController());
    }
    savedAddressesController.loadFavorites();
  }

  _listerTapPosition() async {
    mapController.listenerMapSingleTapping.addListener(() async {
      if (mapController.listenerMapSingleTapping.value != null) {
        GeoPoint position = mapController.listenerMapSingleTapping.value!;
        addMarker(position);
        try {
          place = await NominatimHelper.reverseSearch(
            lat: position.latitude,
            lon: position.longitude,
            zoom: 14,
            addressDetails: true,
            extraTags: true,
            nameDetails: true,
          );
          debugPrint('📍 [PlacePickerOSM] Reverse geocoding successful: ${place?.displayName}');
        } catch (e) {
          debugPrint('📍 [PlacePickerOSM] Reverse geocoding error: $e');
          place = Place(
            placeId: 0,
            osmType: 'node',
            osmId: 0,
            boundingBox: [
              (position.latitude - 0.001).toString(),
              (position.longitude - 0.001).toString(),
              (position.latitude + 0.001).toString(),
              (position.longitude + 0.001).toString(),
            ],
            lat: position.latitude,
            lon: position.longitude,
            displayName: "${position.latitude}, ${position.longitude}",
            placeRank: 0,
            category: 'unknown',
            type: 'unknown',
            importance: 0.0,
          );
        }
        setState(() {});
      }
    });
  }

  addMarker(GeoPoint? position) async {
    if (position != null) {
      // Copy the list to avoid concurrent modification
      final markersCopy = List<GeoPoint>.from(_markers);
      for (var marker in markersCopy) {
        await mapController.removeMarker(marker);
      }
      setState(() {
        _markers.clear();
      });
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await mapController
            .addMarker(position,
                markerIcon: const MarkerIcon(
                  icon: Icon(Icons.location_on, size: 40, color: Colors.blue),
                ))
            .then((v) {
          _markers.add(position);
        });

        try {
          place = await NominatimHelper.reverseSearch(
            lat: position.latitude,
            lon: position.longitude,
            zoom: 14,
            addressDetails: true,
            extraTags: true,
            nameDetails: true,
          );
          debugPrint('📍 [PlacePickerOSM] Reverse geocoding successful: ${place?.displayName}');
        } catch (e) {
          debugPrint('📍 [PlacePickerOSM] Reverse geocoding error: $e');
          place = Place(
            placeId: 0,
            osmType: 'node',
            osmId: 0,
            boundingBox: [
              (position.latitude - 0.001).toString(),
              (position.longitude - 0.001).toString(),
              (position.latitude + 0.001).toString(),
              (position.longitude + 0.001).toString(),
            ],
            lat: position.latitude,
            lon: position.longitude,
            displayName: "${position.latitude}, ${position.longitude}",
            placeRank: 0,
            category: 'unknown',
            type: 'unknown',
            importance: 0.0,
          );
        }
        setState(() {});
        mapController.moveTo(position, animate: true);
      });
    }
  }

  Future<void> _setUserLocation() async {
    try {
      debugPrint('📍 [PlacePickerOSM] _setUserLocation: Getting current location');
      final locationData = await Utils.getCurrentLocation();
      debugPrint('📍 [PlacePickerOSM] _setUserLocation: Location obtained: ${locationData.latitude}, ${locationData.longitude}');
      
      setState(() {
        selectedLocation = GeoPoint(
          latitude: locationData.latitude,
          longitude: locationData.longitude,
        );
      });
      
      await addMarker(selectedLocation!);
      mapController.moveTo(selectedLocation!, animate: true);
      
      try {
        place = await NominatimHelper.reverseSearch(
          lat: selectedLocation!.latitude,
          lon: selectedLocation!.longitude,
          zoom: 14,
          addressDetails: true,
          extraTags: true,
          nameDetails: true,
        );
        debugPrint('📍 [PlacePickerOSM] _setUserLocation: Reverse geocoding successful: ${place?.displayName}');
      } catch (geocodeError) {
        debugPrint('📍 [PlacePickerOSM] _setUserLocation: Reverse geocoding error: $geocodeError');
        place = Place(
          placeId: 0,
          osmType: 'node',
          osmId: 0,
          boundingBox: [
            (selectedLocation!.latitude - 0.001).toString(),
            (selectedLocation!.longitude - 0.001).toString(),
            (selectedLocation!.latitude + 0.001).toString(),
            (selectedLocation!.longitude + 0.001).toString(),
          ],
          lat: selectedLocation!.latitude,
          lon: selectedLocation!.longitude,
          displayName: "${selectedLocation!.latitude}, ${selectedLocation!.longitude}",
          placeRank: 0,
          category: 'unknown',
          type: 'unknown',
          importance: 0.0,
        );
      }
      
      setState(() {});
    } catch (e) {
      debugPrint("📍 [PlacePickerOSM] _setUserLocation: Error getting location: $e");
    }
  }

  void _onLocationSelected(Place selectedPlace) {
    Get.back(result: selectedPlace);
  }

  void _onSavedPlaceSelected(FavoriteLocationModel favorite) {
    final selectedPlace = Place(
      placeId: 0,
      osmType: 'node',
      osmId: 0,
      boundingBox: [],
      lat: favorite.latitude ?? 0.0,
      lon: favorite.longitude ?? 0.0,
      displayName: favorite.address ?? favorite.name ?? '',
      placeRank: 0,
      category: 'favorite',
      type: 'favorite',
      importance: 0.0,
    );
    _onLocationSelected(selectedPlace);
  }

  void _onRecentSearchSelected(String address) {
    // Find the address in recent destinations
    final recent = homeController.recentDestinations.firstWhereOrNull(
      (dest) => dest['address'] == address,
    );
    
    if (recent != null) {
      final selectedPlace = Place(
        placeId: 0,
        osmType: 'node',
        osmId: 0,
        boundingBox: [],
        lat: recent['latitude'] ?? 0.0,
        lon: recent['longitude'] ?? 0.0,
        displayName: address,
        placeRank: 0,
        category: 'recent',
        type: 'recent',
        importance: 0.0,
      );
      _onLocationSelected(selectedPlace);
    }
  }

  @override
  void dispose() {
    mapController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: Column(
        children: [
          // Search Bar with Autocomplete
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildSearchBar(),
          ),
          
          // Content Section
          Expanded(
            child: showMap ? _buildMapView(themeChange) : _buildLocationList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationList() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Saved Places Section
          Obx(() {
            final savedPlaces = savedAddressesController.favoriteLocations
                .where((fav) => fav.type == 'home' || fav.type == 'work' || fav.type == 'airport')
                .toList();
            
            if (savedPlaces.isEmpty) return const SizedBox.shrink();
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    'Saved Places'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                ...savedPlaces.map((favorite) => _buildSavedPlaceItem(favorite)),
                const SizedBox(height: 8),
              ],
            );
          }),
          
          // Recent Searches Section
          Obx(() {
            final recentSearches = homeController.recentDestinations.take(3).toList();
            
            if (recentSearches.isEmpty) return const SizedBox.shrink();
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    'Recent Searches'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                ...recentSearches.map((dest) => _buildRecentSearchItem(dest['address'] ?? '')),
                const SizedBox(height: 8),
              ],
            );
          }),
          
          // Popular Places Section (from user's recent searches)
          Obx(() {
            // Get popular places from recent destinations (excluding the first 3 which are shown in Recent Searches)
            final popularPlaces = homeController.recentDestinations
                .skip(3)
                .take(5)
                .toList();
            
            if (popularPlaces.isEmpty) return const SizedBox.shrink();
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Text(
                    'Popular Places'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                ...popularPlaces.map((dest) => _buildPopularPlaceItem(
                  dest['address'] ?? '',
                  Icons.location_on,
                  onTap: () => _onRecentSearchSelected(dest['address'] ?? ''),
                )),
              ],
            );
          }),
          
          // Map View Toggle
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () {
                setState(() {
                  showMap = true;
                });
                _setUserLocation();
                _listerTapPosition();
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map, color: Colors.blue[700], size: 24),
                    const SizedBox(width: 8),
                    Text(
                      'View on Map'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedPlaceItem(FavoriteLocationModel favorite) {
    IconData icon;
    Color iconColor;
    
    switch (favorite.type) {
      case 'home':
        icon = Icons.home;
        iconColor = Colors.blue;
        break;
      case 'work':
        icon = Icons.work;
        iconColor = Colors.grey;
        break;
      case 'airport':
        icon = Icons.flight;
        iconColor = Colors.blue;
        break;
      default:
        icon = Icons.location_on;
        iconColor = Colors.grey;
    }
    
    String displayName = favorite.name ?? '';
    if (displayName.isEmpty) {
      switch (favorite.type) {
        case 'home':
          displayName = 'Home'.tr;
          break;
        case 'work':
          displayName = 'Work'.tr;
          break;
        case 'airport':
          displayName = 'Airport'.tr;
          break;
        default:
          displayName = 'Saved Place'.tr;
      }
    }
    
    return InkWell(
      onTap: () => _onSavedPlaceSelected(favorite),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    favorite.address ?? '',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearchItem(String address) {
    return InkWell(
      onTap: () => _onRecentSearchSelected(address),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.access_time, color: Colors.grey[600], size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                address,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularPlaceItem(String name, IconData icon, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ?? () async {
        // If no onTap provided, search for the place
        final result = await Get.to(const OsmSearchPlacesApi());
        if (result != null) {
          SearchInfo searchInfo = result;
          textController.text = searchInfo.address.toString();
          await addMarker(searchInfo.point);
          setState(() {
            showMap = true;
          });
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey[600], size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.black87,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView(DarkThemeProvider themeChange) {
    return Stack(
        children: [
          OSMFlutter(
            controller: mapController,
            mapIsLoading: const Center(child: CircularProgressIndicator()),
            osmOption: OSMOption(
              userLocationMarker: UserLocationMaker(
                  personMarker: MarkerIcon(iconWidget: Image.asset("assets/images/pickup.png")),
                  directionArrowMarker: MarkerIcon(iconWidget: Image.asset("assets/images/pickup.png"))),
              isPicker: true,
              zoomOption: const ZoomOption(initZoom: 14),
            ),
            onMapIsReady: (active) {
              if (active) {
                _setUserLocation();
                _listerTapPosition();
              }
            },
          ),
        // Confirm Location Button
          if (place?.displayName != null)
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
              child: Container(
              padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                boxShadow: [
                    BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                    ),
                  ],
                ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.location_on, color: Colors.blue[700], size: 20),
                          const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        place?.displayName ?? '',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          if (place != null) {
                            _onLocationSelected(place!);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Confirm Location'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        // Back to List Button
        Positioned(
          top: 16,
          left: 16,
                  child: InkWell(
            onTap: () {
              setState(() {
                showMap = false;
                      });
                    },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
          ),
        ],
      ),
              child: Icon(Icons.arrow_back, color: Colors.black87, size: 24),
            ),
          ),
        ),
        // My Location Button
        Positioned(
          bottom: place?.displayName != null ? 120 : 16,
          right: 16,
          child: FloatingActionButton(
            onPressed: _setUserLocation,
            backgroundColor: Colors.white,
            child: Icon(Icons.my_location, color: themeChange.getThem() ? AppColors.darkModePrimary : AppColors.primary),
          ),
        ),
      ],
    );
  }

  /// Build search bar with autocomplete
  Widget _buildSearchBar() {
    return GetX<OsmSearchPlaceController>(
      init: searchController,
      builder: (controller) {
        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextField(
                controller: controller.searchTxtController.value,
                focusNode: _searchFocusNode,
                style: GoogleFonts.poppins(
                  color: Colors.black87,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  hintText: 'Where to?'.tr,
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontSize: 16,
                  ),
                  prefixIcon: Icon(Icons.home, color: Colors.blue[700], size: 24),
                  suffixIcon: controller.searchTxtController.value.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: Colors.grey[600], size: 20),
                          onPressed: () {
                            controller.searchTxtController.value.clear();
                            controller.suggestionsList.value = [];
                          },
                        )
                      : Icon(Icons.search, color: Colors.grey[600], size: 24),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onTap: () {
                  _searchFocusNode.requestFocus();
                },
                onSubmitted: (value) {
                  if (value.isNotEmpty && controller.suggestionsList.isNotEmpty) {
                    _onSearchResultSelected(controller.suggestionsList.first);
                  }
                },
              ),
            ),
            // Autocomplete suggestions dropdown
            if (controller.suggestionsList.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.suggestionsList.length,
                  itemBuilder: (context, index) {
                    final suggestion = controller.suggestionsList[index];
                    return InkWell(
                      onTap: () => _onSearchResultSelected(suggestion),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.grey[600], size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                suggestion.address?.name ?? suggestion.address.toString(),
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.black87,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  /// Handle search result selection
  void _onSearchResultSelected(SearchInfo searchInfo) {
    textController.text = searchInfo.address?.name ?? searchInfo.address.toString();
    searchController.searchTxtController.value.text = textController.text;
    searchController.suggestionsList.value = [];
    _searchFocusNode.unfocus();
    addMarker(searchInfo.point);
    setState(() {
      showMap = true;
    });
  }
}
