import 'package:customer/constant/constant.dart';
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class LoyaltyRewardsScreen extends StatefulWidget {
  const LoyaltyRewardsScreen({super.key});

  @override
  State<LoyaltyRewardsScreen> createState() => _LoyaltyRewardsScreenState();
}

class _LoyaltyRewardsScreenState extends State<LoyaltyRewardsScreen> {
  final ApiService _apiService = ApiService.instance;
  bool _isLoading = true;
  int _points = 0;
  List<Map<String, dynamic>> _rewards = [];
  List<Map<String, dynamic>> _redeemedRewards = [];

  @override
  void initState() {
    super.initState();
    _loadLoyaltyData();
  }

  Future<void> _loadLoyaltyData() async {
    setState(() => _isLoading = true);
    try {
      final customerId = await ApiService.instance.getUserId();
      
      // Load points
      final pointsResponse = await _apiService.get<Map<String, dynamic>>(
        '/mobile/customer/loyalty/points',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (pointsResponse.success && pointsResponse.data != null) {
        setState(() {
          _points = (pointsResponse.data!['points'] as num?)?.toInt() ?? 0;
        });
      }
      
      // Load available rewards
      final rewardsResponse = await _apiService.get<List<dynamic>>(
        '/mobile/customer/loyalty/rewards',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) => item as Map<String, dynamic>).toList();
          }
          return <Map<String, dynamic>>[];
        },
      );
      
      if (rewardsResponse.success && rewardsResponse.data != null) {
        setState(() {
          _rewards = rewardsResponse.data!.cast<Map<String, dynamic>>();
        });
      }
      
      // Load redeemed rewards
      final redeemedResponse = await _apiService.get<List<dynamic>>(
        '/mobile/customer/loyalty/redeemed',
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map((item) => item as Map<String, dynamic>).toList();
          }
          return <Map<String, dynamic>>[];
        },
      );
      
      if (redeemedResponse.success && redeemedResponse.data != null) {
        setState(() {
          _redeemedRewards = redeemedResponse.data!.cast<Map<String, dynamic>>();
        });
      }
    } catch (e) {
      ShowToastDialog.showToast('Failed to load loyalty data');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _redeemReward(Map<String, dynamic> reward) async {
    if (_points < (reward['points_required'] as num?)?.toInt() ?? 0) {
      ShowToastDialog.showToast('Insufficient points');
      return;
    }
    
    ShowToastDialog.showLoader('Redeeming reward...');
    try {
      final response = await _apiService.post<Map<String, dynamic>>(
        '/mobile/customer/loyalty/redeem',
        body: {'reward_id': reward['id']},
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      ShowToastDialog.closeLoader();
      if (response.success) {
        ShowToastDialog.showToast('Reward redeemed successfully!');
        await _loadLoyaltyData();
      } else {
        ShowToastDialog.showToast('Failed to redeem reward');
      }
    } catch (e) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: Text(
            'Loyalty Rewards',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Rewards'.tr),
              Tab(text: 'My Rewards'.tr),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Points Display
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primary.withOpacity(0.7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Your Points',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$_points',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Earn points on every ride!',
                          style: GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Tab Content
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Available Rewards
                        _rewards.isEmpty
                            ? Center(
                                child: Text(
                                  'No rewards available',
                                  style: GoogleFonts.poppins(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _rewards.length,
                                itemBuilder: (context, index) {
                                  final reward = _rewards[index];
                                  final pointsRequired = (reward['points_required'] as num?)?.toInt() ?? 0;
                                  final canRedeem = _points >= pointsRequired;
                                  
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  reward['name'] ?? 'Reward',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: AppColors.primary.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(Icons.stars, color: AppColors.primary, size: 18),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      '$pointsRequired pts',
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
                                          ),
                                          if (reward['description'] != null) ...[
                                            const SizedBox(height: 8),
                                            Text(
                                              reward['description'],
                                              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                                            ),
                                          ],
                                          const SizedBox(height: 16),
                                          ButtonThem.buildButton(
                                            context,
                                            title: canRedeem ? 'Redeem'.tr : 'Insufficient Points'.tr,
                                            onPress: canRedeem ? () => _redeemReward(reward) : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                        // Redeemed Rewards
                        _redeemedRewards.isEmpty
                            ? Center(
                                child: Text(
                                  'No redeemed rewards yet',
                                  style: GoogleFonts.poppins(color: Colors.grey),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _redeemedRewards.length,
                                itemBuilder: (context, index) {
                                  final reward = _redeemedRewards[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 16),
                                    child: ListTile(
                                      leading: Icon(Icons.card_giftcard, color: AppColors.primary),
                                      title: Text(
                                        reward['name'] ?? 'Reward',
                                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                                      ),
                                      subtitle: Text(
                                        'Redeemed on ${reward['redeemed_at'] ?? 'N/A'}',
                                        style: GoogleFonts.poppins(fontSize: 12),
                                      ),
                                      trailing: reward['status'] == 'active'
                                          ? Icon(Icons.check_circle, color: Colors.green)
                                          : Icon(Icons.pending, color: Colors.orange),
                                    ),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}









