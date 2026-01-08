import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/subscription_plan_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

class RidePassesScreen extends StatefulWidget {
  const RidePassesScreen({super.key});

  @override
  State<RidePassesScreen> createState() => _RidePassesScreenState();
}

class _RidePassesScreenState extends State<RidePassesScreen> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  List<SubscriptionPlanModel> _plans = [];
  SubscriptionPlanModel? _activePass;

  @override
  void initState() {
    super.initState();
    _loadPlans();
    _loadActivePass();
  }

  Future<void> _loadPlans() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.get<List<dynamic>>(
        '/subscription-plans',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) => SubscriptionPlanModel.fromJson(item as Map<String, dynamic>)).toList();
          }
          return <SubscriptionPlanModel>[];
        },
      );

      if (response.success && response.data != null) {
        final plansList = (response.data! as List).map((item) => SubscriptionPlanModel.fromJson(item as Map<String, dynamic>)).toList();
        setState(() {
          _plans = plansList.where((plan) => plan.isEnable == true).toList();
        });
      }
    } catch (e) {
      ShowToastDialog.showToast('Failed to load subscription plans');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadActivePass() async {
    try {
      // Load customer's active subscription from API
      final customerId = await ApiService.instance.getUserId();
      final response = await _apiService.get<Map<String, dynamic>>(
        '/customers/$customerId/subscription',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        final subscriptionData = response.data!;
        if (subscriptionData['active_subscription'] != null) {
          setState(() {
            _activePass = SubscriptionPlanModel.fromJson(subscriptionData['active_subscription'] as Map<String, dynamic>);
          });
        }
      }
    } catch (e) {
      // No active subscription or API not available
    }
  }

  Future<void> _purchasePlan(SubscriptionPlanModel plan) async {
    ShowToastDialog.showLoader('Processing...');
    try {
      final customerId = await ApiService.instance.getUserId();
      final response = await _apiService.post<Map<String, dynamic>>(
        '/subscription-plans/$customerId/purchase',
        body: {
          'plan_id': plan.id,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      ShowToastDialog.closeLoader();
      if (response.success) {
        ShowToastDialog.showToast('Ride pass purchased successfully!');
        await _loadActivePass();
      } else {
        ShowToastDialog.showToast('Failed to purchase ride pass');
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Ride Passes'.tr,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Active Pass Card
                  if (_activePass != null) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.card_membership, color: Colors.white, size: 28),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Active Pass'.tr,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _activePass!.name ?? 'Ride Pass',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (_activePass!.bookingLimit != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              '${_activePass!.bookingLimit} rides remaining'.tr,
                              style: GoogleFonts.poppins(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                  
                  // Available Plans
                  Text(
                    'Available Plans'.tr,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  if (_plans.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Text(
                          'No ride passes available'.tr,
                          style: GoogleFonts.poppins(color: Colors.grey),
                        ),
                      ),
                    )
                  else
                    ..._plans.map((plan) => _buildPlanCard(context, plan)),
                ],
              ),
            ),
    );
  }

  Widget _buildPlanCard(BuildContext context, SubscriptionPlanModel plan) {
    final isActive = _activePass?.id == plan.id;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? AppColors.primary : Colors.grey[300]!,
          width: isActive ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Plan Image/Header
          if (plan.image != null && plan.image!.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: plan.image!,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => Container(
                  height: 150,
                  color: AppColors.primary.withOpacity(0.1),
                  child: Icon(Icons.card_membership, size: 50, color: AppColors.primary),
                ),
              ),
            ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Plan Name & Price
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        plan.name ?? 'Ride Pass',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      Constant.amountShow(amount: plan.price ?? '0'),
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                
                // Description
                if (plan.description != null && plan.description!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    plan.description!,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
                
                // Plan Points/Features
                if (plan.planPoints != null && plan.planPoints!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ...plan.planPoints!.map((point) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            point,
                            style: GoogleFonts.poppins(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
                
                // Booking Limit
                if (plan.bookingLimit != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.directions_car, color: AppColors.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '${plan.bookingLimit} rides included'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Purchase Button
                const SizedBox(height: 16),
                if (isActive)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Active Pass'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ButtonThem.buildButton(
                    context,
                    title: 'Purchase Pass'.tr,
                    onPress: () => _purchasePlan(plan),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

