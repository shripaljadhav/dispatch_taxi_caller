import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/text_field_them.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class DailyGoalsScreen extends StatefulWidget {
  const DailyGoalsScreen({super.key});

  @override
  State<DailyGoalsScreen> createState() => _DailyGoalsScreenState();
}

class _DailyGoalsScreenState extends State<DailyGoalsScreen> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  bool _isSaving = false;
  double? _dailyGoal;
  final TextEditingController _goalController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get<Map<String, dynamic>>('/mobile/driver/goals');
      if (response.success && response.data != null) {
        setState(() {
          _dailyGoal = response.data!['daily_goal']?.toDouble();
          _goalController.text = _dailyGoal?.toStringAsFixed(2) ?? '';
        });
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to load goals: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGoal() async {
    if (_dailyGoal == null || _dailyGoal! < 0) {
      Get.snackbar('Error', 'Please enter a valid goal amount');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/driver/goals',
        body: {
          'daily_goal': _dailyGoal,
        },
      );

      if (response.success) {
        Get.snackbar('Success', 'Daily goal saved successfully');
        Get.back();
      } else {
        Get.snackbar('Error', response.message);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to save goal: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Daily Goals',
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
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Set Your Daily Goal',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Set a target amount you want to earn each day. Track your progress and celebrate when you reach your goal!',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Daily Goal Amount',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFieldThem.buildTextFiled(
                    context,
                    hintText: 'Enter daily goal (e.g., 500.00)',
                    controller: _goalController,
                    keyBoardType: TextInputType.number,
                    onChanged: (value) {
                      _dailyGoal = double.tryParse(value);
                    },
                  ),
                  const SizedBox(height: 24),
                  if (_dailyGoal != null && _dailyGoal! > 0)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Your daily goal is set to ${_dailyGoal!.toStringAsFixed(2)}. You can track your progress on the home screen.',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.green[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveGoal,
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
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(
                              'Save Goal',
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






