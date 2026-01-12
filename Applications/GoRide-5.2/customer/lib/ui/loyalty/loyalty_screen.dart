import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:provider/provider.dart';

class LoyaltyScreen extends StatefulWidget {
  const LoyaltyScreen({Key? key}) : super(key: key);

  @override
  State<LoyaltyScreen> createState() => _LoyaltyScreenState();
}

class _LoyaltyScreenState extends State<LoyaltyScreen> {
  int _points = 0;
  String _tier = 'Silver';
  int _pointsToNext = 0;
  List<dynamic> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLoyaltyData();
  }

  Future<void> _loadLoyaltyData() async {
    setState(() => _isLoading = true);
    try {
      final pointsResponse = await ApiService.get('/mobile/user/loyalty');
      final transactionsResponse = await ApiService.get('/mobile/user/loyalty/transactions');
      
      if (pointsResponse['success']) {
        setState(() {
          _points = int.tryParse(pointsResponse['data']['points'].toString()) ?? 0;
          _tier = pointsResponse['data']['tier'] ?? 'Silver';
          _pointsToNext = int.tryParse(pointsResponse['data']['points_to_next_tier'].toString()) ?? 0;
          _transactions = transactionsResponse['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _redeemPoints(int points, double discount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Redeem Points?'),
        content: Text('Redeem $points points for \$${discount.toStringAsFixed(2)} off your next ride?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('REDEEM')),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final response = await ApiService.post('/mobile/user/loyalty/redeem', {'points': points});
        if (response['success']) {
          Get.snackbar('Success', 'Points redeemed! Discount applied to next ride', backgroundColor: Colors.green, colorText: Colors.white);
          _loadLoyaltyData();
        }
      } catch (e) {
        Get.snackbar('Error', 'Failed to redeem points');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Loyalty Rewards'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.background,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: RefreshIndicator(
                onRefresh: _loadLoyaltyData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Points Card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 8,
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
                                'Your Points'.tr,
                                style: GoogleFonts.poppins(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white24,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _tier,
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$_points',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (_pointsToNext > 0) ...[
                            LinearProgressIndicator(
                              value: (_points % 1000) / 1000,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation(Colors.white),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$_pointsToNext points to next tier'.tr,
                              style: GoogleFonts.poppins(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Redeem Options
                    Text(
                      'Redeem Points'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _redeemCard(100, 5.0, themeChange)),
                        const SizedBox(width: 12),
                        Expanded(child: _redeemCard(250, 15.0, themeChange)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _redeemCard(500, 35.0, themeChange)),
                        const SizedBox(width: 12),
                        Expanded(child: _redeemCard(1000, 80.0, themeChange)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // History
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Points History'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: Text('View All'.tr),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_transactions.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.history_outlined,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No transactions yet'.tr,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Your points history will appear here'.tr,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey[500],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ..._transactions.take(5).map((tx) => _buildTransactionTile(tx, themeChange)).toList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _redeemCard(int points, double discount, DarkThemeProvider themeChange) {
    final canRedeem = _points >= points;
    return Container(
      decoration: BoxDecoration(
        color: themeChange.getThem() 
            ? AppColors.darkContainerBackground 
            : AppColors.containerBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: themeChange.getThem() 
              ? AppColors.darkContainerBorder 
              : AppColors.containerBorder,
          width: 0.5,
        ),
        boxShadow: themeChange.getThem()
            ? null
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: InkWell(
        onTap: canRedeem ? () => _redeemPoints(points, discount) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                '$points pts',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: canRedeem ? AppColors.primary : Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              const Icon(Icons.arrow_downward, size: 16, color: Colors.grey),
              const SizedBox(height: 4),
              Text(
                '\$${discount.toStringAsFixed(0)} OFF',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: canRedeem ? Colors.green : Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: canRedeem ? Colors.green.shade100 : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  canRedeem ? 'REDEEM'.tr : 'LOCKED'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: canRedeem ? Colors.green.shade800 : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(dynamic tx, DarkThemeProvider themeChange) {
    final points = int.tryParse(tx['points'].toString()) ?? 0;
    final type = tx['type'] ?? '';
    final isEarned = type == 'earned';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: themeChange.getThem() 
            ? AppColors.darkContainerBackground 
            : AppColors.containerBackground,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(
          color: themeChange.getThem() 
              ? AppColors.darkContainerBorder 
              : AppColors.containerBorder,
          width: 0.5,
        ),
        boxShadow: themeChange.getThem()
            ? null
            : [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isEarned ? Colors.green.shade100 : Colors.orange.shade100,
          child: Icon(
            isEarned ? Icons.add : Icons.redeem,
            color: isEarned ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(
          tx['description'] ?? 'Transaction'.tr,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          tx['created_at'] ?? '',
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Text(
          '${isEarned ? '+' : '-'}$points pts',
          style: GoogleFonts.poppins(
            color: isEarned ? Colors.green : Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}


