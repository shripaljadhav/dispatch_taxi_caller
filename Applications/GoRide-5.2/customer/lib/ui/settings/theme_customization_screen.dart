import 'package:customer/themes/app_colors.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class ThemeCustomizationScreen extends StatelessWidget {
  const ThemeCustomizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Theme Customization',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Mode Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theme Mode',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  RadioListTile<int>(
                    title: const Text('Light'),
                    subtitle: const Text('Always use light theme'),
                    value: 1,
                    groupValue: themeChange.darkTheme,
                    onChanged: (value) {
                      if (value != null) {
                        themeChange.darkTheme = value;
                      }
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('Dark'),
                    subtitle: const Text('Always use dark theme'),
                    value: 0,
                    groupValue: themeChange.darkTheme,
                    onChanged: (value) {
                      if (value != null) {
                        themeChange.darkTheme = value;
                      }
                    },
                  ),
                  RadioListTile<int>(
                    title: const Text('System Default'),
                    subtitle: const Text('Follow device theme'),
                    value: 2,
                    groupValue: themeChange.darkTheme,
                    onChanged: (value) {
                      if (value != null) {
                        themeChange.darkTheme = value;
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Accent Color Selection
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Accent Color',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildColorOption(context, Colors.blue, 'Blue'),
                      _buildColorOption(context, Colors.green, 'Green'),
                      _buildColorOption(context, Colors.orange, 'Orange'),
                      _buildColorOption(context, Colors.purple, 'Purple'),
                      _buildColorOption(context, Colors.red, 'Red'),
                      _buildColorOption(context, Colors.teal, 'Teal'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Preview Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preview',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Sample Card',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'This is how your app will look with the selected theme.',
                          style: GoogleFonts.poppins(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildColorOption(BuildContext context, Color color, String name) {
    return GestureDetector(
      onTap: () {
        // In a real implementation, this would update the app's accent color
        Get.snackbar(
          'Color Selected',
          '$name color will be applied after app restart',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey[300]!, width: 2),
        ),
        child: Center(
          child: Text(
            name[0],
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}










