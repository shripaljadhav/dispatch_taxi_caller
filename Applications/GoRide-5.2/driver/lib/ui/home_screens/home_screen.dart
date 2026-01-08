import 'package:driver/constant/constant.dart';
import 'package:driver/constant/collection_name.dart';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/controller/earnings_controller.dart';
import 'package:driver/controller/home_controller.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/ui/earnings/earnings_dashboard_screen.dart';
import 'package:driver/ui/earnings/daily_goals_screen.dart';
import 'package:driver/ui/home_screens/map_first_orders_screen.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/responsive.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:badges/badges.dart' as badges;
import 'package:confetti/confetti.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Stream<DriverUserModel?> _getDriverProfileStream() async* {
    // Placeholder stream - implement when needed
    final api = ApiRepository();
    final driver = await api.getCurrentDriver();
    yield driver;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: GetX<HomeController>(
          init: HomeController(),
          dispose: (state) {
            // Stream cleanup handled by controller
          },
          builder: (controller) {
            return Scaffold(
              backgroundColor: AppColors.primary,
              body: controller.isLoading.value
                ? Constant.loader(context)
                : Column(
                    children: [
                      // Top Section: Earnings Card & Online/Offline Toggle (Scrollable)
                      SingleChildScrollView(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Column(
                            children: [
                            // Earnings Card (Prominent)
                            GetX<EarningsController>(
                              init: EarningsController(),
                              builder: (earningsController) {
                                // Load day earnings once - only if period is not 'day' and not currently loading
                                // Use a static flag to prevent multiple calls
                                if (earningsController.selectedPeriod.value != 'day' && 
                                    !earningsController.isLoading.value) {
                                  // Use a microtask to avoid calling during build
                                  Future.microtask(() {
                                    if (earningsController.selectedPeriod.value != 'day' && 
                                        !earningsController.isLoading.value) {
                                      earningsController.loadEarnings(period: 'day');
                                    }
                                  });
                                }
                                
                                // Use day period earnings if available
                                final todayEarnings = earningsController.selectedPeriod.value == 'day'
                                    ? earningsController.earningsData.value?.summary
                                    : null;
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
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
                                            "Today's Earnings".tr,
                                            style: GoogleFonts.poppins(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            todayEarnings != null
                                                ? Constant.amountShow(amount: todayEarnings.netEarnings.toString())
                                                : Constant.amountShow(amount: '0'),
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 24,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Get.to(() => const EarningsDashboardScreen());
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            'View All'.tr,
                                            style: GoogleFonts.poppins(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            // Daily Goals Progress Card
                            _buildDailyGoalsProgress(context, controller),
                            const SizedBox(height: 12),
                            // Wallet Warning (if needed)
                            if ((double.tryParse(controller.driverModel.value.walletAmount?.toString() ?? '0') ?? 0.0) <
                                (double.tryParse(Constant.minimumDepositToRideAccept ?? '0') ?? 0.0))
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.orange),
                                  ),
                                  child: Text(
                                    "You need minimum ${Constant.amountShow(amount: Constant.minimumDepositToRideAccept ?? '0')} wallet to accept orders".tr,
                                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                                    textAlign: TextAlign.center,
                                  ),
                              ),
                            ),
                            // Quick Stats Bar
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Expanded(
                                    child: _buildQuickStat(
                                      context,
                                      'Rides Today'.tr,
                                      controller.isActiveValue.value.toString(),
                                      Icons.directions_car,
                                    ),
                                  ),
                                  Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
                                  Expanded(
                                    child: StreamBuilder<DriverUserModel?>(
                                      stream: _getDriverProfileStream(),
                                      builder: (context, snapshot) {
                                        if (!snapshot.hasData || snapshot.data == null) {
                                          return _buildQuickStat(context, 'Rating'.tr, '0.0', Icons.star);
                                        }
                                        final driverModel = snapshot.data!;
                                        final rating = driverModel.reviewsCount != null && driverModel.reviewsCount != "0"
                                            ? (double.tryParse(driverModel.reviewsSum ?? '0') ?? 0.0) /
                                                (double.tryParse(driverModel.reviewsCount ?? '1') ?? 1.0)
                                            : 0.0;
                                        return _buildQuickStat(
                                          context,
                                          'Rating'.tr,
                                          rating.toStringAsFixed(1),
                                          Icons.star,
                                        );
                                      },
                                    ),
                                  ),
                                  Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
                                  Expanded(
                                    child: Builder(
                                      builder: (context) {
                                        final earningsController = Get.find<EarningsController>();
                                        final todayEarnings = earningsController.earningsData.value?.summary?.netEarnings ?? 0.0;
                                        return _buildQuickStat(
                                          context,
                                          'Earnings'.tr,
                                          Constant.amountShow(amount: todayEarnings.toString()),
                                          Icons.attach_money,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                      Expanded(
                        child: Container(
                          width: Responsive.width(100, context),
                          decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.background, borderRadius: const BorderRadius.only(topLeft: Radius.circular(25), topRight: Radius.circular(25))),
                          child: Stack(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: controller.widgetOptions.elementAt(controller.selectedIndex.value),
                              ),
                              // Map view toggle button (only on New Orders tab)
                              if (controller.selectedIndex.value == 0)
                                Positioned(
                                  bottom: 16,
                                  right: 16,
                                  child: FloatingActionButton(
                                    onPressed: () {
                                      Get.to(() => const MapFirstOrdersScreen());
                                    },
                                    backgroundColor: AppColors.primary,
                                    child: const Icon(Icons.map, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
              bottomNavigationBar: BottomNavigationBar(
                items: <BottomNavigationBarItem>[
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset("assets/icons/ic_new.png", width: 18, color: controller.selectedIndex.value == 0 ? AppColors.darkModePrimary : Colors.white),
                    ),
                    label: 'New'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset("assets/icons/ic_accepted.png", width: 18, color: controller.selectedIndex.value == 1 ? AppColors.darkModePrimary : Colors.white),
                    ),
                    label: 'Accepted'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: badges.Badge(
                      badgeContent: Text(controller.isActiveValue.value.toString()),
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Image.asset("assets/icons/ic_active.png", width: 18, color: controller.selectedIndex.value == 2 ? AppColors.darkModePrimary : Colors.white),
                      ),
                    ),
                    label: 'Active'.tr,
                  ),
                  BottomNavigationBarItem(
                    icon: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: Image.asset("assets/icons/ic_completed.png", width: 18, color: controller.selectedIndex.value == 3 ? AppColors.darkModePrimary : Colors.white),
                    ),
                    label: 'Completed'.tr,
                  ),
                ],
                backgroundColor: AppColors.primary,
                type: BottomNavigationBarType.fixed,
                currentIndex: controller.selectedIndex.value,
                selectedItemColor: AppColors.darkModePrimary,
                unselectedItemColor: Colors.white,
                selectedFontSize: 12,
                unselectedFontSize: 12,
                onTap: controller.onItemTapped),
            );
          }),
    );
  }

  Widget _buildQuickStat(BuildContext context, String label, String value, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.8),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  /// Build daily goals progress widget with celebration animation
  Widget _buildDailyGoalsProgress(BuildContext context, HomeController controller) {
    return _DailyGoalsProgressWidget(controller: controller);
  }
}

/// Daily Goals Progress Widget with Celebration Animation
class _DailyGoalsProgressWidget extends StatefulWidget {
  final HomeController controller;
  
  const _DailyGoalsProgressWidget({required this.controller});

  @override
  State<_DailyGoalsProgressWidget> createState() => _DailyGoalsProgressWidgetState();
}

class _DailyGoalsProgressWidgetState extends State<_DailyGoalsProgressWidget> {
  late ConfettiController _confettiController;
  bool _hasShownCelebration = false;
  bool _previousGoalReached = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _loadDailyGoalAndEarnings(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }
        
        final dailyGoal = snapshot.data!['daily_goal'] as double?;
        final todayEarnings = snapshot.data!['today_earnings'] as double? ?? 0.0;
        
        if (dailyGoal == null || dailyGoal <= 0) {
          return InkWell(
            onTap: () {
              Get.to(() => const DailyGoalsScreen());
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.flag, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Set your daily goal to track progress'.tr,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
                ],
              ),
            ),
          );
        }
        
        final progress = (todayEarnings / dailyGoal).clamp(0.0, 1.0);
        final isGoalReached = todayEarnings >= dailyGoal;
        
        // Trigger celebration animation when goal is reached
        if (isGoalReached && !_previousGoalReached && !_hasShownCelebration) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _confettiController.play();
            _hasShownCelebration = true;
          });
        }
        _previousGoalReached = isGoalReached;
        
        return Stack(
          children: [
            // Confetti overlay
            if (isGoalReached)
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: 3.14 / 2, // Down
                  maxBlastForce: 5,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 20,
                  gravity: 0.1,
                  shouldLoop: false,
                ),
              ),
            InkWell(
          onTap: () {
            Get.to(() => const DailyGoalsScreen());
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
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
                      'Daily Goal'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: isGoalReached ? Colors.green : AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: isGoalReached ? Colors.green : AppColors.primary,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Constant.amountShow(amount: todayEarnings.toStringAsFixed(2)),
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isGoalReached ? Colors.green : AppColors.primary,
                      ),
                    ),
                    Text(
                      'of ${Constant.amountShow(amount: dailyGoal.toStringAsFixed(2))}',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                if (isGoalReached)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.celebration, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            'Goal reached! 🎉'.tr,
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ),
        ],
      );
      },
    );
  }

  /// Load daily goal and today's earnings
  Future<Map<String, dynamic>> _loadDailyGoalAndEarnings() async {
    try {
      final apiService = ApiService.instance;
      
      // Load daily goal
      final goalResponse = await apiService.get<Map<String, dynamic>>('/mobile/driver/goals');
      final dailyGoal = goalResponse.success && goalResponse.data != null
          ? goalResponse.data!['daily_goal']?.toDouble()
          : null;
      
      // Load today's earnings
      final earningsResponse = await apiService.get<Map<String, dynamic>>(
        '/mobile/driver/earnings',
        queryParams: {'period': 'day'},
      );
      
      double todayEarnings = 0.0;
      if (earningsResponse.success && earningsResponse.data != null) {
        final summary = earningsResponse.data!['summary'];
        if (summary != null) {
          todayEarnings = (summary['net_earnings'] as num?)?.toDouble() ?? 0.0;
        }
      }
      
      return {
        'daily_goal': dailyGoal,
        'today_earnings': todayEarnings,
      };
    } catch (e) {
      return {'daily_goal': null, 'today_earnings': 0.0};
    }
  }
}
