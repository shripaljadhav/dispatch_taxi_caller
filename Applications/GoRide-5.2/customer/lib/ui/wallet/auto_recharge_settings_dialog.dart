import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class AutoRechargeSettingsDialog extends StatefulWidget {
  const AutoRechargeSettingsDialog({super.key});

  @override
  State<AutoRechargeSettingsDialog> createState() => _AutoRechargeSettingsDialogState();
}

class _AutoRechargeSettingsDialogState extends State<AutoRechargeSettingsDialog> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  bool _isSaving = false;
  bool _autoRechargeEnabled = false;
  double? _threshold;
  double? _rechargeAmount;
  final TextEditingController _thresholdController = TextEditingController();
  final TextEditingController _rechargeAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get<Map<String, dynamic>>('/mobile/wallet/auto-recharge');
      if (response.success && response.data != null) {
        setState(() {
          _autoRechargeEnabled = response.data!['auto_recharge_enabled'] ?? false;
          _threshold = response.data!['auto_recharge_threshold']?.toDouble();
          _rechargeAmount = response.data!['auto_recharge_amount']?.toDouble();
          _thresholdController.text = _threshold?.toStringAsFixed(2) ?? '';
          _rechargeAmountController.text = _rechargeAmount?.toStringAsFixed(2) ?? '';
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load settings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSettings() async {
    if (_autoRechargeEnabled) {
      if (_threshold == null || _threshold! <= 0) {
        Get.snackbar('Error', 'Please enter a valid threshold amount');
        return;
      }
      if (_rechargeAmount == null || _rechargeAmount! <= 0) {
        Get.snackbar('Error', 'Please enter a valid recharge amount');
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/wallet/auto-recharge',
        body: {
          'auto_recharge_enabled': _autoRechargeEnabled,
          'auto_recharge_threshold': _autoRechargeEnabled ? _threshold : null,
          'auto_recharge_amount': _autoRechargeEnabled ? _rechargeAmount : null,
        },
      );

      if (response.success) {
        Get.snackbar('Success', 'Auto-recharge settings saved');
        Get.back();
      } else {
        Get.snackbar('Error', response.message);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save settings: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _rechargeAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Auto-Recharge Settings',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SwitchListTile(
                      title: Text(
                        'Enable Auto-Recharge',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                      subtitle: Text(
                        'Automatically recharge wallet when balance falls below threshold',
                        style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
                      ),
                      value: _autoRechargeEnabled,
                      onChanged: (value) {
                        setState(() => _autoRechargeEnabled = value);
                      },
                    ),
                    if (_autoRechargeEnabled) ...[
                      const SizedBox(height: 16),
                      TextFieldThem.buildTextFiled(
                        context,
                        hintText: 'Threshold Amount (e.g., 5.00)',
                        controller: _thresholdController,
                        keyBoardType: TextInputType.number,
                        onChanged: (value) {
                          _threshold = double.tryParse(value);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFieldThem.buildTextFiled(
                        context,
                        hintText: 'Recharge Amount (e.g., 20.00)',
                        controller: _rechargeAmountController,
                        keyBoardType: TextInputType.number,
                        onChanged: (value) {
                          _rechargeAmount = double.tryParse(value);
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isSaving ? null : () => Get.back(),
                          child: Text('Cancel', style: GoogleFonts.poppins()),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _saveSettings,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : Text('Save', style: GoogleFonts.poppins()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}




