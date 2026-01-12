import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class PreferencesScreen extends StatefulWidget {
  const PreferencesScreen({Key? key}) : super(key: key);

  @override
  State<PreferencesScreen> createState() => _PreferencesScreenState();
}

class _PreferencesScreenState extends State<PreferencesScreen> {
  bool _isLoading = true;
  String _preferredVehicle = 'any';
  bool _femaleDriversOnly = false;
  bool _musicPreference = true;
  String _temperature = 'normal';
  bool _conversation = true;
  final _specialNeedsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/mobile/preferences');
      if (response['success']) {
        final data = response['data'];
        setState(() {
          _preferredVehicle = data['preferred_vehicle_type'] ?? 'any';
          _femaleDriversOnly = data['allow_female_drivers_only'] == true || data['allow_female_drivers_only'] == 1;
          _musicPreference = data['music_preference'] == true || data['music_preference'] == 1;
          _temperature = data['temperature_preference'] ?? 'normal';
          _conversation = data['conversation_preference'] == true || data['conversation_preference'] == 1;
          _specialNeedsController.text = data['special_needs'] ?? '';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    try {
      final response = await ApiService.put('/mobile/preferences', {
        'preferred_vehicle_type': _preferredVehicle,
        'allow_female_drivers_only': _femaleDriversOnly,
        'music_preference': _musicPreference,
        'temperature_preference': _temperature,
        'conversation_preference': _conversation,
        'special_needs': _specialNeedsController.text,
      });
      if (response['success']) {
        Get.snackbar('Saved', 'Preferences updated successfully', backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save preferences');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ride Preferences'),
        actions: [
          TextButton(onPressed: _savePreferences, child: const Text('SAVE', style: TextStyle(color: Colors.white))),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('Vehicle Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [
                    _vehicleChip('any', 'Any', Icons.local_taxi),
                    _vehicleChip('economy', 'Economy', Icons.directions_car),
                    _vehicleChip('comfort', 'Comfort', Icons.car_rental),
                    _vehicleChip('premium', 'Premium', Icons.directions_car_filled),
                  ],
                ),
                const Divider(height: 32),
                const Text('Driver Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Female drivers only'),
                  subtitle: const Text('Prefer female drivers when available'),
                  value: _femaleDriversOnly,
                  onChanged: (value) => setState(() => _femaleDriversOnly = value),
                ),
                const Divider(height: 32),
                const Text('Comfort Preferences', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SwitchListTile(
                  title: const Text('Music'),
                  subtitle: const Text('Allow music during ride'),
                  value: _musicPreference,
                  onChanged: (value) => setState(() => _musicPreference = value),
                ),
                const SizedBox(height: 8),
                const Text('Temperature', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'cold', label: Text('Cold'), icon: Icon(Icons.ac_unit)),
                    ButtonSegment(value: 'normal', label: Text('Normal')),
                    ButtonSegment(value: 'warm', label: Text('Warm'), icon: Icon(Icons.wb_sunny)),
                  ],
                  selected: {_temperature},
                  onSelectionChanged: (Set<String> newSelection) {
                    setState(() => _temperature = newSelection.first);
                  },
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Conversation'),
                  subtitle: const Text('Open to conversation with driver'),
                  value: _conversation,
                  onChanged: (value) => setState(() => _conversation = value),
                ),
                const Divider(height: 32),
                const Text('Special Needs', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _specialNeedsController,
                  decoration: const InputDecoration(
                    hintText: 'E.g., Wheelchair accessible, Child seat needed',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue.shade700),
                      const SizedBox(width: 12),
                      Expanded(child: Text('These preferences help us provide better service. Some preferences may not always be available.', style: TextStyle(fontSize: 12, color: Colors.blue.shade700))),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _vehicleChip(String value, String label, IconData icon) {
    final isSelected = _preferredVehicle == value;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _preferredVehicle = value);
      },
    );
  }
}



