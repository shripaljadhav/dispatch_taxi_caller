// import removed - not needed
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/dash_board_controller.dart';
import 'package:driver/controller/driver_profile_controller.dart';
import 'package:driver/model/driver_rules_model.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/service_model.dart';
import 'package:driver/model/vehicle_type_model.dart';
import 'package:driver/model/zone_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class VehicleInformationController extends GetxController {
  final ApiRepository _api = ApiRepository();
  
  Rx<TextEditingController> vehicleNumberController = TextEditingController().obs;
  Rx<TextEditingController> seatsController = TextEditingController().obs;
  Rx<TextEditingController> registrationDateController = TextEditingController().obs;
  Rx<TextEditingController> driverRulesController = TextEditingController().obs;
  Rx<TextEditingController> zoneNameController = TextEditingController().obs;
  Rx<TextEditingController> acPerKmRate = TextEditingController().obs;
  Rx<TextEditingController> nonAcPerKmRate = TextEditingController().obs;
  Rx<TextEditingController> acNonAcWithoutPerKmRate = TextEditingController().obs;
  Rx<DateTime?> selectedDate = DateTime.now().obs;

  RxBool isLoading = true.obs;

  Rx<String> selectedColor = "".obs;
  List<String> carColorList = <String>['Red', 'Black', 'White', 'Blue', 'Green', 'Orange', 'Silver', 'Gray', 'Yellow', 'Brown', 'Gold', 'Beige', 'Purple'].obs;
  List<String> sheetList = <String>['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11', '12', '13', '14', '15'].obs;

  @override
  void onInit() {
    // TODO: implement onInit
    getVehicleTye();
    super.onInit();
  }

  RxList<VehicleTypeModel> vehicleList = <VehicleTypeModel>[].obs;
  Rx<VehicleTypeModel> selectedVehicle = VehicleTypeModel().obs;
  // Map to store Firebase ID -> MySQL integer ID for vehicle types loaded from API
  Map<String, int> vehicleTypeIdMap = {};
  var colors = [
    AppColors.serviceColor1,
    AppColors.serviceColor2,
    AppColors.serviceColor3,
  ];
  Rx<DriverUserModel> driverModel = DriverUserModel().obs;
  RxList<DriverRulesModel> driverRulesList = <DriverRulesModel>[].obs;
  RxList<DriverRulesModel> selectedDriverRulesList = <DriverRulesModel>[].obs;

  RxList<ServiceModel> serviceList = <ServiceModel>[].obs;
  Rx<ServiceModel> selectedServiceType = ServiceModel().obs;
  RxList<ZoneModel> zoneList = <ZoneModel>[].obs;
  RxList selectedZone = <String>[].obs;
  RxString zoneString = "".obs;

  getVehicleTye() async {
    isLoading.value = true;
    debugPrint('🟡 [VehicleInformationController] Starting to load vehicle information...');
    
    try {
      
      // Load services from API
      try {
        debugPrint('🟡 [VehicleInformationController] Loading services from API...');
        final services = await _api.getServices();
        serviceList.value = services;
        debugPrint('✅ [VehicleInformationController] Services loaded: ${services.length}');
      } catch (e) {
        debugPrint('❌ [VehicleInformationController] Error loading services: $e');
      }

      // Load zones from API
      try {
        debugPrint('🟡 [VehicleInformationController] Loading zones from API...');
        final zones = await _api.getZones();
        if (zones != null && zones.isNotEmpty) {
          zoneList.value = zones.map((z) => ZoneModel.fromJson(z)).toList();
          debugPrint('✅ [VehicleInformationController] Zones loaded: ${zones.length}');
        }
      } catch (e) {
        debugPrint('❌ [VehicleInformationController] Error loading zones: $e');
      }

      // Load driver profile from API
      DriverUserModel? profile;
      try {
        profile = await _api.getCurrentDriver();
        if (profile != null) {
          driverModel.value = profile;
          
          // Populate vehicle information if available
          if (driverModel.value.vehicleInformation != null) {
            final vehicleInfo = driverModel.value.vehicleInformation!;
            
            if (vehicleInfo.vehicleNumber != null) {
              vehicleNumberController.value.text = vehicleInfo.vehicleNumber.toString();
            }
            
            // Fix null check error - check if registrationDate exists before using it
            if (vehicleInfo.registrationDate != null) {
              selectedDate.value = vehicleInfo.registrationDate!;
              if (selectedDate.value != null) {
                registrationDateController.value.text = DateFormat("dd-MM-yyyy").format(selectedDate.value!);
              }
            }
            
            if (vehicleInfo.vehicleColor != null) {
              selectedColor.value = vehicleInfo.vehicleColor.toString();
            }
            
            seatsController.value.text = vehicleInfo.seats ?? "2";
            
            if (vehicleInfo.acPerKmRate != null && vehicleInfo.acPerKmRate!.isNotEmpty) {
              acPerKmRate.value.text = vehicleInfo.acPerKmRate ?? '';
            } else if (vehicleInfo.nonAcPerKmRate != null && vehicleInfo.nonAcPerKmRate!.isNotEmpty) {
              nonAcPerKmRate.value.text = vehicleInfo.nonAcPerKmRate ?? '';
            }
            
            if (vehicleInfo.perKmRate != null && vehicleInfo.perKmRate!.isNotEmpty) {
              acNonAcWithoutPerKmRate.value.text = vehicleInfo.perKmRate ?? '';
            }
          }

          // Populate zones
          if (driverModel.value.zoneIds != null) {
            for (var element in driverModel.value.zoneIds!) {
              List<ZoneModel> list = zoneList.where((p0) => p0.id == element).toList();
              if (list.isNotEmpty) {
                selectedZone.add(element);
                zoneString.value = "$zoneString${zoneString.isEmpty ? "" : ","} ${Constant.localizationName(list.first.name)}";
              }
            }
            zoneNameController.value.text = zoneString.value;
          }
          
          // Set selected service
          for (var element in serviceList) {
            if (element.id == driverModel.value.serviceId) {
              selectedServiceType.value = element;
              break;
            }
          }
        }
      } catch (e) {
        debugPrint('Error loading driver profile: $e');
        if (profile != null) {
          driverModel.value = profile;
        }
      }

      // Load vehicle types from API
      try {
        debugPrint('🟡 [VehicleInformationController] Loading vehicle types from API...');
        final response = await ApiService.instance.get<List>(
          '/vehicle-types',
          requireAuth: false,
          parser: (data) {
            if (data is Map && data['data'] != null) {
              return data['data'] as List;
            }
            return data as List;
          },
        );
        
        if (response.success && response.data != null) {
          final vehicleTypes = (response.data as List)
              .map((json) => VehicleTypeModel.fromJson(json as Map<String, dynamic>))
              .toList();
          
          Map<String, int> idMap = {};
          for (var vt in vehicleTypes) {
            if (vt.id != null) {
              // Use id as key (no firebaseId needed)
              idMap[vt.id!] = int.tryParse(vt.id!) ?? 0;
            }
          }
          
          debugPrint('🟡 [VehicleInformationController] Vehicle types: ${vehicleTypes.length}, ID map: ${idMap.length}');
          
          // Store the ID mapping for later use
          vehicleTypeIdMap.clear();
          vehicleTypeIdMap.addAll(idMap);
          
          if (vehicleTypes.isNotEmpty) {
            vehicleList.assignAll(vehicleTypes);
            debugPrint('✅ [VehicleInformationController] Vehicle types loaded from API: ${vehicleTypes.length}');
            if (driverModel.value.vehicleInformation != null) {
              final savedVehicleTypeId = driverModel.value.vehicleInformation!.vehicleTypeId;
              for (var element in vehicleList) {
                // Match by Firebase ID or integer ID (stored as string)
                if (element.id == savedVehicleTypeId) {
                  selectedVehicle.value = element;
                  break;
                }
              }
            }
          } else {
            debugPrint('⚠️ [VehicleInformationController] No vehicle types from API');
          }
        }
      } catch (e, stackTrace) {
        debugPrint('❌ [VehicleInformationController] Error loading vehicle types: $e');
        debugPrint('❌ [VehicleInformationController] Stack trace: $stackTrace');
      }

      // Load driver rules from API
      try {
        final rules = await _api.getDriverRules();
        if (rules != null) {
          // DriverRulesModel expects a list, but API returns a single object
          // Convert to list format if needed
          if (rules is List) {
            driverRulesList.value = (rules as List).map((r) => DriverRulesModel.fromJson(r as Map<String, dynamic>)).toList();
          } else if (rules is Map) {
            // If it's a single object, wrap it in a list
            driverRulesList.value = [DriverRulesModel.fromJson(rules as Map<String, dynamic>)];
          }
        if (driverModel.value.vehicleInformation != null) {
          if (driverModel.value.vehicleInformation!.driverRules != null) {
            for (var element in driverModel.value.vehicleInformation!.driverRules!) {
              selectedDriverRulesList.add(element);
            }
          }
        }
      }
      } catch (e) {
        debugPrint('Error loading driver rules: $e');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [VehicleInformationController] Error in getVehicleTye: $e');
      debugPrint('❌ [VehicleInformationController] Stack trace: $stackTrace');
    } finally {
      debugPrint('🟡 [VehicleInformationController] Setting isLoading to false');
      isLoading.value = false;
      update();
      debugPrint('✅ [VehicleInformationController] Vehicle information loading completed');
    }
  }

  saveDetails() async {
    ShowToastDialog.showLoader("Please wait".tr);
    debugPrint('🟡 [VehicleInformationController] saveDetails() called');
    try {
      debugPrint('🟡 [VehicleInformationController] Validating inputs...');
      debugPrint('🟡 [VehicleInformationController] selectedServiceType.id: ${selectedServiceType.value.id}');
      debugPrint('🟡 [VehicleInformationController] selectedZone: ${selectedZone.length}');
      debugPrint('🟡 [VehicleInformationController] selectedVehicle.id: ${selectedVehicle.value.id}');
      debugPrint('🟡 [VehicleInformationController] selectedDate: ${selectedDate.value}');
      
      if (selectedServiceType.value.id == null || (selectedServiceType.value.id?.isEmpty ?? true)) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: Service type not selected');
        ShowToastDialog.showToast("Please select a service type".tr);
        return;
      }

      if (selectedZone.isEmpty) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: No zone selected');
        ShowToastDialog.showToast("Please select at least one zone".tr);
        return;
      }

      if (selectedVehicle.value.id == null || (selectedVehicle.value.id?.isEmpty ?? true)) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: Vehicle type not selected');
        ShowToastDialog.showToast("Please select a vehicle type".tr);
        return;
      }

      if (selectedDate.value == null) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: Registration date not selected');
        ShowToastDialog.showToast("Please select registration date".tr);
        return;
      }

      // Get integer vehicle type ID from map (if loaded from API) or parse from string
      int? vehicleTypeIntId;
      if (selectedVehicle.value.id != null) {
        debugPrint('🟡 [VehicleInformationController] Looking up vehicle type ID: ${selectedVehicle.value.id}');
        debugPrint('🟡 [VehicleInformationController] vehicleTypeIdMap keys: ${vehicleTypeIdMap.keys.toList()}');
        // Try to get from map first (for API-loaded vehicle types)
        vehicleTypeIntId = vehicleTypeIdMap[selectedVehicle.value.id];
        debugPrint('🟡 [VehicleInformationController] Found in map: $vehicleTypeIntId');
        // If not in map, try to parse as integer (in case it's already an integer ID as string)
        if (vehicleTypeIntId == null) {
          vehicleTypeIntId = int.tryParse(selectedVehicle.value.id!);
          debugPrint('🟡 [VehicleInformationController] Parsed from string: $vehicleTypeIntId');
        }
        
        // If still null and it looks like a Firebase ID (not numeric), try to fetch from API
        if (vehicleTypeIntId == null && !RegExp(r'^\d+$').hasMatch(selectedVehicle.value.id!)) {
          debugPrint('🟡 [VehicleInformationController] Firebase ID detected: ${selectedVehicle.value.id}, fetching integer ID from API...');
          
          try {
            final apiService = ApiService.instance;
            final firebaseId = selectedVehicle.value.id!;
            
            // Method 1: Try direct lookup using show endpoint (accepts Firebase ID)
            try {
              debugPrint('🟡 [VehicleInformationController] Trying direct lookup: /vehicle-types/$firebaseId');
              var response = await apiService.get<dynamic>(
                '/vehicle-types/$firebaseId',
                requireAuth: false, // Try public first
                parser: (data) {
                  if (data is Map && data.containsKey('data')) {
                    final vehicleType = data['data'] as Map?;
                    if (vehicleType != null) {
                      final id = vehicleType['id'];
                      return id is int ? id : int.tryParse(id.toString());
                    }
                  }
                  return null;
                },
              );
              
              if (response.success && response.data != null) {
                vehicleTypeIntId = response.data as int?;
                debugPrint('✅ [VehicleInformationController] Found integer ID from direct lookup: $vehicleTypeIntId');
              }
            } catch (e1) {
              debugPrint('⚠️ [VehicleInformationController] Direct lookup failed: $e1');
            }
            
            // Method 2: If direct lookup failed, try listing all and finding match
            if (vehicleTypeIntId == null) {
              debugPrint('🟡 [VehicleInformationController] Trying list endpoint to find match...');
              
              // Helper function to find vehicle type ID from API response
              int? findVehicleTypeId(dynamic data) {
                dynamic vehicleTypesData = data;
                if (data is Map && data.containsKey('data')) {
                  vehicleTypesData = data['data'];
                  if (vehicleTypesData is Map && vehicleTypesData.containsKey('data')) {
                    vehicleTypesData = vehicleTypesData['data'];
                  }
                }
                
                if (vehicleTypesData is List) {
                  for (var item in vehicleTypesData) {
                    if (item is Map) {
                      final itemFirebaseId = item['firebase_id']?.toString();
                      final id = item['id'];
                      if (itemFirebaseId == firebaseId || id?.toString() == firebaseId) {
                        final intId = id is int ? id : int.tryParse(id.toString());
                        debugPrint('✅ [VehicleInformationController] Found matching: firebase_id=$itemFirebaseId, id=$intId');
                        return intId;
                      }
                    }
                  }
                }
                return null;
              }
              
              // Try public route first
              try {
                var response = await apiService.get<dynamic>(
                  '/vehicle-types',
                  queryParams: {'is_enabled': '1', 'is_active': '1'},
                  requireAuth: false,
                  parser: findVehicleTypeId,
                );
                
                if (response.success && response.data != null) {
                  vehicleTypeIntId = response.data as int?;
                  debugPrint('✅ [VehicleInformationController] Found integer ID from list (public): $vehicleTypeIntId');
                }
              } catch (publicError) {
                debugPrint('⚠️ [VehicleInformationController] Public list failed: $publicError, trying with auth...');
                
                // Try with auth
                try {
                  var response = await apiService.get<dynamic>(
                    '/vehicle-types',
                    queryParams: {'is_enabled': '1', 'is_active': '1'},
                    requireAuth: true,
                    parser: findVehicleTypeId,
                  );
                  
                  if (response.success && response.data != null) {
                    vehicleTypeIntId = response.data as int?;
                    debugPrint('✅ [VehicleInformationController] Found integer ID from list (auth): $vehicleTypeIntId');
                  }
                } catch (authError) {
                  debugPrint('❌ [VehicleInformationController] Auth list also failed: $authError');
                }
              }
            }
            
            // Store in map for future use
            if (vehicleTypeIntId != null && selectedVehicle.value.id != null) {
              vehicleTypeIdMap[selectedVehicle.value.id!] = vehicleTypeIntId;
              debugPrint('✅ [VehicleInformationController] Stored mapping: ${selectedVehicle.value.id} -> $vehicleTypeIntId');
            } else {
              debugPrint('❌ [VehicleInformationController] Could not find vehicle type ID for Firebase ID: ${selectedVehicle.value.id}');
            }
          } catch (e) {
            debugPrint('❌ [VehicleInformationController] Error fetching vehicle type ID from API: $e');
          }
        }
      }
      
      if (vehicleTypeIntId == null) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: Invalid vehicle type ID');
        ShowToastDialog.showToast("Invalid vehicle type selected. Please try again.".tr);
        return;
      }

      // Get integer service ID
      int? serviceIntId;
      if (selectedServiceType.value.id != null) {
        serviceIntId = int.tryParse(selectedServiceType.value.id!);
        debugPrint('🟡 [VehicleInformationController] Service ID parsed: $serviceIntId from ${selectedServiceType.value.id}');
      }
      
      if (serviceIntId == null) {
        ShowToastDialog.closeLoader();
        debugPrint('❌ [VehicleInformationController] Validation failed: Invalid service ID: ${selectedServiceType.value.id}');
        ShowToastDialog.showToast("Invalid service type selected".tr);
        return;
      }
      
      debugPrint('✅ [VehicleInformationController] All validations passed');

      // Prepare request body for API (backend expects strings for seats and rates)
      final requestBody = {
        'service_id': serviceIntId, // Use integer ID for API
        'zone_ids': selectedZone.toList(),
        'vehicle_number': vehicleNumberController.value.text,
        'vehicle_color': selectedColor.value,
        'vehicle_type_id': vehicleTypeIntId, // Use integer ID for API
        'seats': seatsController.value.text.isNotEmpty ? seatsController.value.text : '2', // Backend expects string
        'registration_date': DateFormat('yyyy-MM-dd').format(selectedDate.value!),
        'ac_per_km_rate': acPerKmRate.value.text.isNotEmpty ? acPerKmRate.value.text : null, // Backend expects string
        'non_ac_per_km_rate': nonAcPerKmRate.value.text.isNotEmpty ? nonAcPerKmRate.value.text : null, // Backend expects string
        'per_km_rate': acNonAcWithoutPerKmRate.value.text.isNotEmpty ? acNonAcWithoutPerKmRate.value.text : null, // Backend expects string
        'driver_rules': selectedDriverRulesList.map((rule) => rule.id).toList(),
      };

      debugPrint('🟡 [VehicleInformationController] Updating vehicle information via API...');
      debugPrint('🟡 [VehicleInformationController] Request body: $requestBody');

      // Call API to update vehicle information
      final apiService = ApiService.instance;
      debugPrint('🟡 [VehicleInformationController] Making PUT request to /mobile/driver/vehicle-information');
      
      final response = await apiService.put<Map<String, dynamic>>(
        '/mobile/driver/vehicle-information',
        body: requestBody,
        requireAuth: true,
        parser: (data) {
          debugPrint('🟡 [VehicleInformationController] API response received: $data');
          return data as Map<String, dynamic>;
        },
      );

      debugPrint('🟡 [VehicleInformationController] API call completed: success=${response.success}, message=${response.message}');
      ShowToastDialog.closeLoader();

      if (response.success) {
        ShowToastDialog.showToast("Information update successfully".tr);
        debugPrint('✅ [VehicleInformationController] Vehicle information updated successfully');
        
        // Reload driver profile in DriverProfileController so dashboard gets updated data
        try {
          final profileController = Get.find<DriverProfileController>();
          await profileController.loadDriverProfile(showLoading: false);
          debugPrint('✅ [VehicleInformationController] Driver profile reloaded after save');
        } catch (e) {
          debugPrint('⚠️ [VehicleInformationController] Could not reload profile: $e');
        }
        
        // Navigate back to home screen (dashboard index 0)
        try {
          final dashBoardController = Get.find<DashBoardController>();
          dashBoardController.onSelectItem(0); // Navigate to home screen
          Get.back(); // Close vehicle information screen
        } catch (e) {
          debugPrint('Error navigating after save: $e');
          // Fallback: just go back
          Get.back();
        }
      } else {
        ShowToastDialog.showToast(
          response.message ?? "Failed to update information".tr,
        );
        debugPrint('❌ [VehicleInformationController] Failed to update: ${response.message}');
      }
    } catch (e, stackTrace) {
      ShowToastDialog.closeLoader();
      debugPrint('❌ [VehicleInformationController] Error saving vehicle information: $e');
      debugPrint('❌ [VehicleInformationController] Stack trace: $stackTrace');
      ShowToastDialog.showToast(
        "Error saving information: ${e.toString()}".tr,
      );
    }
  }
}
