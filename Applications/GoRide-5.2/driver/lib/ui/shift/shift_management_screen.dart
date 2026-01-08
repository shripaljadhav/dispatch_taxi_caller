import 'package:driver/constant/constant.dart';
import 'package:driver/controller/shift_controller.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/button_them.dart';
import 'package:driver/themes/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ShiftManagementScreen extends StatelessWidget {
  const ShiftManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<ShiftController>(
      init: ShiftController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: AppColors.primary,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            title: Text(
              'Shift Management'.tr,
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(25),
                topRight: Radius.circular(25),
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Current Shift Status Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            controller.isShiftActive.value
                                ? Icons.work
                                : Icons.work_off,
                            size: 48,
                            color: controller.isShiftActive.value
                                ? Colors.green
                                : Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.isShiftActive.value
                                ? 'Shift Active'.tr
                                : 'Shift Inactive'.tr,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 20,
                            ),
                          ),
                          if (controller.isShiftActive.value && controller.shiftStartTime.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              'Started: ${DateFormat('MMM dd, hh:mm a').format(DateTime.parse(controller.shiftStartTime.value))}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Real-time Statistics
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatItem(
                                  context,
                                  'Duration'.tr,
                                  controller.getFormattedDuration(),
                                  Icons.access_time,
                                ),
                                _buildStatItem(
                                  context,
                                  'Rides'.tr,
                                  controller.currentRides.value.toString(),
                                  Icons.directions_car,
                                ),
                                _buildStatItem(
                                  context,
                                  'Earnings'.tr,
                                  Constant.amountShow(amount: controller.currentEarnings.value.toStringAsFixed(2)),
                                  Icons.attach_money,
                                ),
                              ],
                            ),
                            if (controller.totalBreakMinutes.value > 0) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.blue[50],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.pause_circle, size: 16, color: Colors.blue[700]),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Break Time: ${controller.formatDuration(controller.totalBreakMinutes.value)}'.tr,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.blue[900],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                          if (controller.isOnBreak.value) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.orange),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.pause, color: Colors.orange, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'On Break'.tr,
                                    style: GoogleFonts.poppins(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 20),
                          // Start/End Shift Button
                          if (!controller.isShiftActive.value)
                            ButtonThem.buildButton(
                              context,
                              title: 'Start Shift'.tr,
                              onPress: () => controller.startShift(),
                            )
                          else ...[
                            Row(
                              children: [
                                Expanded(
                                  child: ButtonThem.buildBorderButton(
                                    context,
                                    title: controller.isOnBreak.value
                                        ? 'End Break'.tr
                                        : 'Start Break'.tr,
                                    onPress: () {
                                      if (controller.isOnBreak.value) {
                                        controller.endBreak();
                                      } else {
                                        controller.startBreak();
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ButtonThem.buildButton(
                                    context,
                                    title: 'End Shift'.tr,
                                    onPress: () => controller.endShift(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Shift History
                  Text(
                    'Shift History'.tr,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (controller.shiftHistory.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'No shift history'.tr,
                            style: GoogleFonts.poppins(color: Colors.grey[600]),
                          ),
                        ),
                      ),
                    )
                  else
                    ...controller.shiftHistory.map((shift) => _buildShiftHistoryCard(context, shift)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildShiftHistoryCard(BuildContext context, Map<String, dynamic> shift) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        leading: Icon(
          Icons.history,
          color: AppColors.primary,
        ),
        title: Text(
          'Shift ${shift['id']?.toString() ?? ''}',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (shift['start_time'] != null || shift['started_at'] != null)
              Text(
                'Started: ${DateFormat('MMM dd, hh:mm a').format(DateTime.parse((shift['start_time'] ?? shift['started_at']).toString()))}',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
            if (shift['end_time'] != null || shift['ended_at'] != null)
              Text(
                'Ended: ${DateFormat('MMM dd, hh:mm a').format(DateTime.parse((shift['end_time'] ?? shift['ended_at']).toString()))}',
                style: GoogleFonts.poppins(fontSize: 12),
              ),
            if (shift['total_rides'] != null)
              Text(
                'Rides: ${shift['total_rides']}',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
              ),
            if (shift['total_earnings'] != null)
              Text(
                'Earnings: ${Constant.amountShow(amount: shift['total_earnings'].toString())}',
                style: GoogleFonts.poppins(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.w600),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              shift['duration']?.toString() ?? shift['working_minutes']?.toString() ?? '',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            if (shift['total_break_minutes'] != null && shift['total_break_minutes'] > 0)
              Text(
                'Break: ${shift['total_break_minutes']}m',
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: AppColors.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

