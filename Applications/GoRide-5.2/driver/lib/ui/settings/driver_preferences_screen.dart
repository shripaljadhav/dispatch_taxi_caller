import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/text_field_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class DriverPreferencesScreen extends StatefulWidget {
  const DriverPreferencesScreen({super.key});

  @override
  State<DriverPreferencesScreen> createState() =>
      _DriverPreferencesScreenState();
}

class _DriverPreferencesScreenState extends State<DriverPreferencesScreen> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _autoAcceptEnabled = false;
  double? _minFare;
  double? _maxDistance;
  List<int> _selectedServiceTypes = [];
  List<Map<String, dynamic>> _availableServices = [];

  final TextEditingController _minFareController = TextEditingController();
  final TextEditingController _maxDistanceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _loadServices();
  }

  Future<void> _loadServices() async {
    // Load available services from API
    try {
      // TODO: Load services from API
      // _availableServices = await ApiRepository().getServices();
    } catch (e) {
      Get.snackbar('Error', 'Failed to load services: $e');
    }
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService
          .get<Map<String, dynamic>>('/mobile/driver/preferences');
      if (response.success && response.data != null) {
        setState(() {
          _autoAcceptEnabled = response.data!['auto_accept_enabled'] ?? false;
          _minFare = response.data!['min_fare']?.toDouble();
          _maxDistance = response.data!['max_distance']?.toDouble();
          _selectedServiceTypes =
              (response.data!['service_types'] as List<dynamic>?)
                      ?.map((e) => e as int)
                      .toList() ??
                  [];
          _minFareController.text = _minFare?.toStringAsFixed(2) ?? '';
          _maxDistanceController.text = _maxDistance?.toStringAsFixed(2) ?? '';
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load preferences: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    if (_autoAcceptEnabled) {
      if (_minFare == null || _minFare! < 0) {
        Get.snackbar('Error', 'Please enter a valid minimum fare');
        return;
      }
      if (_maxDistance == null || _maxDistance! < 0) {
        Get.snackbar('Error', 'Please enter a valid maximum distance');
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/driver/preferences',
        body: {
          'auto_accept_enabled': _autoAcceptEnabled,
          'min_fare': _autoAcceptEnabled ? _minFare : null,
          'max_distance': _autoAcceptEnabled ? _maxDistance : null,
          'service_types': _autoAcceptEnabled ? _selectedServiceTypes : [],
        },
      );

      if (response.success) {
        Get.snackbar('Success', 'Preferences saved successfully');
        Get.back();
      } else {
        Get.snackbar('Error', response.message);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save preferences: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _minFareController.dispose();
    _maxDistanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Auto-Accept Preferences',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SwitchListTile(
                    title: Text(
                      'Enable Auto-Accept',
                      style: GoogleFonts.poppins(
                          fontSize: 18, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'Automatically accept rides that match your preferences',
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: Colors.grey[600]),
                    ),
                    value: _autoAcceptEnabled,
                    onChanged: (value) {
                      setState(() => _autoAcceptEnabled = value);
                    },
                  ),
                  const Divider(),
                  if (_autoAcceptEnabled) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Minimum Fare',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextFieldThem.buildTextFiled(
                      context,
                      hintText: 'Enter minimum fare (e.g., 50.00)',
                      controller: _minFareController,
                      keyBoardType: TextInputType.number,
                      onChanged: (value) {
                        _minFare = double.tryParse(value);
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Maximum Distance (km)',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    TextFieldThem.buildTextFiled(
                      context,
                      hintText: 'Enter maximum distance (e.g., 10.0)',
                      controller: _maxDistanceController,
                      keyBoardType: TextInputType.number,
                      onChanged: (value) {
                        _maxDistance = double.tryParse(value);
                      },
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Service Types',
                      style: GoogleFonts.poppins(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    if (_availableServices.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No services available',
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      )
                    else
                      ..._availableServices.map((service) {
                        final serviceId = service['id'] as int;
                        final isSelected =
                            _selectedServiceTypes.contains(serviceId);
                        return CheckboxListTile(
                          title: Text(service['name'] ?? 'Service'),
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
                        );
                      }),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePreferences,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              'Save Preferences',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
