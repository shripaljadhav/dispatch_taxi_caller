import 'package:customer/constant/constant.dart';
import 'package:customer/controller/enhanced_wallet_controller.dart';
import 'package:customer/controller/wallet_controller.dart';
import 'package:customer/model/wallet_transaction_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:customer/ui/orders/complete_order_screen.dart';
import 'package:customer/ui/intercityOrders/intercity_complete_order_screen.dart';
import 'package:customer/ui/wallet/wallet_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:customer/services/api_repository.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class EnhancedWalletScreen extends StatelessWidget {
  EnhancedWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<EnhancedWalletController>(
      init: EnhancedWalletController(),
      builder: (enhancedController) {
        return Scaffold(
          body: enhancedController.isLoading.value
              ? Constant.loader()
              : Column(
                  children: [
                    // Header with Balance
                    Container(
                      height: Responsive.width(35, context),
                      width: Responsive.width(100, context),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                          ],
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                                    onPressed: () => Get.back(),
                                  ),
                                  Text(
                                    'My Wallet'.tr,
                                    style: GoogleFonts.poppins(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Total Balance'.tr,
                                style: GoogleFonts.poppins(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                Constant.amountShow(amount: enhancedController.walletBalance.value),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 32,
                                ),
                              ),
                              const SizedBox(height: 20),
                              // Quick Top-up Amounts
                              SizedBox(
                                height: 50,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: enhancedController.quickAmounts.map((amount) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 10),
                                      child: InkWell(
                                        onTap: () {
                                          _showTopUpDialog(context, amount, enhancedController);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(25),
                                            border: Border.all(color: Colors.white.withOpacity(0.3)),
                                          ),
                                          child: Center(
                                            child: Text(
                                              Constant.amountShow(amount: amount),
                                              style: GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Content Area
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.background,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(25),
                            topRight: Radius.circular(25),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Summary Cards
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _buildSummaryCard(
                                      context,
                                      'Total Credit'.tr,
                                      Constant.amountShow(amount: enhancedController.getTotalCredit().toString()),
                                      Colors.green,
                                      Icons.arrow_downward,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _buildSummaryCard(
                                      context,
                                      'Total Debit'.tr,
                                      Constant.amountShow(amount: enhancedController.getTotalDebit().toString()),
                                      Colors.red,
                                      Icons.arrow_upward,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Filters
                            _buildFilters(context, enhancedController),
                            // Transactions List
                            Expanded(
                              child: enhancedController.getFilteredTransactions().isEmpty
                                  ? Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.account_balance_wallet_outlined, size: 64, color: Colors.grey[400]),
                                          const SizedBox(height: 16),
                                          Text(
                                            'No transactions found'.tr,
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  : RefreshIndicator(
                                      onRefresh: () => enhancedController.loadTransactions(),
                                      child: ListView.builder(
                                        padding: const EdgeInsets.all(16),
                                        itemCount: enhancedController.getFilteredTransactions().length,
                                        itemBuilder: (context, index) {
                                          final transaction = enhancedController.getFilteredTransactions()[index];
                                          return _buildTransactionCard(context, transaction, themeChange);
                                        },
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildSummaryCard(BuildContext context, String title, String amount, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, EnhancedWalletController controller) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter by Type'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildFilterChip(context, controller, 'all', 'All'.tr),
                _buildFilterChip(context, controller, 'credit', 'Credit'.tr),
                _buildFilterChip(context, controller, 'debit', 'Debit'.tr),
                _buildFilterChip(context, controller, 'topup', 'Top-up'.tr),
                _buildFilterChip(context, controller, 'ride', 'Rides'.tr),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildPeriodChip(context, controller, 'all', 'All Time'.tr),
                _buildPeriodChip(context, controller, 'today', 'Today'.tr),
                _buildPeriodChip(context, controller, 'week', 'This Week'.tr),
                _buildPeriodChip(context, controller, 'month', 'This Month'.tr),
                _buildPeriodChip(context, controller, 'year', 'This Year'.tr),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, EnhancedWalletController controller, String value, String label) {
    final isSelected = controller.selectedFilter.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => controller.changeFilter(value),
        selectedColor: AppColors.primary,
        labelStyle: GoogleFonts.poppins(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildPeriodChip(BuildContext context, EnhancedWalletController controller, String value, String label) {
    final isSelected = controller.selectedPeriod.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) => controller.changePeriod(value),
        selectedColor: AppColors.primary.withOpacity(0.2),
        labelStyle: GoogleFonts.poppins(
          color: isSelected ? AppColors.primary : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildTransactionCard(BuildContext context, WalletTransactionModel transaction, DarkThemeProvider themeChange) {
    final amount = double.tryParse(transaction.amount ?? '0') ?? 0;
    final isCredit = amount > 0;
    final date = transaction.createdDate?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          if (transaction.orderType == 'city') {
            final order = await _api.getOrderById(transaction.transactionId.toString());
            if (order != null) {
              Get.to(CompleteOrderScreen(), arguments: {'orderModel': order});
            }
          } else if (transaction.orderType == 'intercity') {
            final order = await _api.getIntercityOrderById(transaction.transactionId.toString());
            if (order != null) {
              Get.to(IntercityCompleteOrderScreen(), arguments: {'orderModel': order});
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: (isCredit ? Colors.green : Colors.red).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isCredit ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.note ?? 'Transaction'.tr,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (transaction.paymentType != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        transaction.paymentType!,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                    if (date != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy • hh:mm a').format(date),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                '${isCredit ? '+' : '-'}${Constant.amountShow(amount: amount.abs().toString())}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isCredit ? Colors.green : Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTopUpDialog(BuildContext context, String amount, EnhancedWalletController enhancedController) {
    final walletController = Get.find<WalletController>();
    walletController.amountController.value.text = amount;
    Get.back(); // Close enhanced wallet screen
    Get.to(() => const WalletScreen()); // Navigate to wallet screen with amount pre-filled
  }
}

