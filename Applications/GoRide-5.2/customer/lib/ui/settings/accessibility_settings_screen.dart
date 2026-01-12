import 'package:customer/themes/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccessibilitySettingsScreen extends StatefulWidget {
  const AccessibilitySettingsScreen({super.key});

  @override
  State<AccessibilitySettingsScreen> createState() => _AccessibilitySettingsScreenState();
}

class _AccessibilitySettingsScreenState extends State<AccessibilitySettingsScreen> {
  double _textScaleFactor = 1.0;
  bool _screenReaderEnabled = true;
  bool _highContrast = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _textScaleFactor = prefs.getDouble('text_scale_factor') ?? 1.0;
      _screenReaderEnabled = prefs.getBool('screen_reader_enabled') ?? true;
      _highContrast = prefs.getBool('high_contrast') ?? false;
      _reduceMotion = prefs.getBool('reduce_motion') ?? false;
    });
  }

  Future<void> _saveTextScale(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('text_scale_factor', value);
    setState(() => _textScaleFactor = value);
  }

  Future<void> _saveScreenReader(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('screen_reader_enabled', value);
    setState(() => _screenReaderEnabled = value);
  }

  Future<void> _saveHighContrast(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('high_contrast', value);
    setState(() => _highContrast = value);
  }

  Future<void> _saveReduceMotion(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('reduce_motion', value);
    setState(() => _reduceMotion = value);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: _textScaleFactor),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            'Accessibility Settings',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Text Size
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Text Size',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${(_textScaleFactor * 100).toInt()}%',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Slider(
                      value: _textScaleFactor,
                      min: 0.8,
                      max: 2.0,
                      divisions: 12,
                      label: '${(_textScaleFactor * 100).toInt()}%',
                      onChanged: _saveTextScale,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Small', style: GoogleFonts.poppins(fontSize: 12)),
                        Text('Default', style: GoogleFonts.poppins(fontSize: 14)),
                        Text('Large', style: GoogleFonts.poppins(fontSize: 16)),
                        Text('Extra Large', style: GoogleFonts.poppins(fontSize: 18)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'This is a preview of how text will appear at ${(_textScaleFactor * 100).toInt()}% size.',
                        style: GoogleFonts.poppins(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Screen Reader
            Card(
              child: SwitchListTile(
                title: Text(
                  'Screen Reader Support',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Enable enhanced screen reader labels'),
                value: _screenReaderEnabled,
                onChanged: _saveScreenReader,
              ),
            ),
            const SizedBox(height: 16),
            
            // High Contrast
            Card(
              child: SwitchListTile(
                title: Text(
                  'High Contrast Mode',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Increase contrast for better visibility'),
                value: _highContrast,
                onChanged: _saveHighContrast,
              ),
            ),
            const SizedBox(height: 16),
            
            // Reduce Motion
            Card(
              child: SwitchListTile(
                title: Text(
                  'Reduce Motion',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                subtitle: const Text('Minimize animations and transitions'),
                value: _reduceMotion,
                onChanged: _saveReduceMotion,
              ),
            ),
            const SizedBox(height: 16),
            
            // Accessibility Info
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Accessibility Tips',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTip('Use larger text for easier reading'),
                    _buildTip('Enable screen reader for voice navigation'),
                    _buildTip('High contrast improves visibility in bright light'),
                    _buildTip('Reduce motion helps with motion sensitivity'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.blue[700]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.blue[900],
              ),
            ),
          ),
        ],
      ),
    );
  }
}










