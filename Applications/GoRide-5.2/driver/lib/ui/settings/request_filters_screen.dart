import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Request Filters Screen
/// Allows drivers to set preferences for filtering incoming ride requests
class RequestFiltersScreen extends StatefulWidget {
  const RequestFiltersScreen({super.key});

  @override
  State<RequestFiltersScreen> createState() => _RequestFiltersScreenState();
}

class _RequestFiltersScreenState extends State<RequestFiltersScreen> {
  double _minFare = 0.0;
  double _maxDistance = 50.0; // km
  final Set<String> _selectedServiceTypes = {};
  bool _autoAcceptEnabled = false;
  bool _isLoading = false;
  final ApiRepository _api = ApiRepository();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      _minFare = prefs.getDouble('driver_min_fare') ?? 0.0;
      _maxDistance = prefs.getDouble('driver_max_distance') ?? 50.0;
      _autoAcceptEnabled = prefs.getBool('driver_auto_accept_enabled') ?? false;
      
      final serviceTypesString = prefs.getString('driver_selected_service_types');
      if (serviceTypesString != null) {
        _selectedServiceTypes.addAll(serviceTypesString.split(','));
      }

      // Load available services
      final services = await _api.getServices();
      if (services != null && services.isNotEmpty) {
        // If no services selected, select all by default
        if (_selectedServiceTypes.isEmpty) {
          _selectedServiceTypes.addAll(services.map((s) => s.id ?? '').where((id) => id.isNotEmpty));
        }
      }
    } catch (e) {
      ShowToastDialog.showToast('Failed to load preferences'.tr);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _savePreferences() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('driver_min_fare', _minFare);
      await prefs.setDouble('driver_max_distance', _maxDistance);
      await prefs.setBool('driver_auto_accept_enabled', _autoAcceptEnabled);
      await prefs.setString('driver_selected_service_types', _selectedServiceTypes.join(','));

      // TODO: Save to backend API when endpoint is ready
      // await ApiService.instance.post('/mobile/driver/preferences', body: {
      //   'min_fare': _minFare,
      //   'max_distance': _maxDistance,
      //   'auto_accept_enabled': _autoAcceptEnabled,
      //   'service_types': _selectedServiceTypes.toList(),
      // });

      ShowToastDialog.showToast('Preferences saved successfully'.tr);
      Get.back();
    } catch (e) {
      ShowToastDialog.showToast('Failed to save preferences'.tr);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Request Filters'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: _isLoading
          ? Constant.loader(context)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Auto-Accept Toggle
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Auto-Accept Requests'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Automatically accept requests matching your criteria'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        Switch(
                          value: _autoAcceptEnabled,
                          onChanged: (value) {
                            setState(() {
                              _autoAcceptEnabled = value;
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Min Fare Slider
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Minimum Fare'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              Constant.amountShow(amount: _minFare.toStringAsFixed(0)),
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Slider(
                          value: _minFare,
                          min: 0,
                          max: 500,
                          divisions: 50,
                          label: Constant.amountShow(amount: _minFare.toStringAsFixed(0)),
                          onChanged: (value) {
                            setState(() {
                              _minFare = value;
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                        Text(
                          'Only accept rides with fare above this amount'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Max Distance Slider
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Maximum Pickup Distance'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${_maxDistance.toStringAsFixed(1)} ${Constant.distanceType}',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Slider(
                          value: _maxDistance,
                          min: 1,
                          max: 100,
                          divisions: 99,
                          label: '${_maxDistance.toStringAsFixed(1)} ${Constant.distanceType}',
                          onChanged: (value) {
                            setState(() {
                              _maxDistance = value;
                            });
                          },
                          activeColor: AppColors.primary,
                        ),
                        Text(
                          'Only accept rides within this distance from your location'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Service Type Checkboxes
                  FutureBuilder(
                    future: _api.getServices(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data == null || snapshot.data!.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      final services = snapshot.data!;

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Service Types'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...services.map((service) {
                              final serviceId = service.id ?? '';
                              final isSelected = _selectedServiceTypes.contains(serviceId);
                              final serviceName = service.title?.firstWhere(
                                (t) => t.type == Constant.getLanguage().code,
                                orElse: () => service.title!.first,
                              ).title ?? 'Service';

                              return CheckboxListTile(
                                value: isSelected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedServiceTypes.add(serviceId);
                                    } else {
                                      _selectedServiceTypes.remove(serviceId);
                                    }
                                  });
                                },
                                title: Text(
                                  serviceName,
                                  style: GoogleFonts.poppins(),
                                ),
                                activeColor: AppColors.primary,
                                controlAffinity: ListTileControlAffinity.leading,
                              );
                            }).toList(),
                            Text(
                              'Select which service types you want to receive requests for'.tr,
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  // Save Button
                  ButtonThem.buildButton(
                    context,
                    title: 'Save Preferences'.tr,
                    btnWidthRatio: Responsive.width(100, context),
                    onPress: _savePreferences,
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }
}

