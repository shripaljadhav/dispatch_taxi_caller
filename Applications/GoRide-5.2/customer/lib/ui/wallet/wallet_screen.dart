import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:provider/provider.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _isLoading = true;
  double _balance = 0.0;
  List<dynamic> _transactions = [];
  final _topupController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadWalletData();
  }

  Future<void> _loadWalletData() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.instance.get('/mobile/wallet/balance');
      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        setState(() {
          _balance = double.tryParse(data['balance'].toString()) ?? 0.0;
          _isLoading = false;
        });
        _loadTransactions();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load wallet: $e');
    }
  }

  Future<void> _loadTransactions() async {
    try {
      final response = await ApiService.instance.get('/mobile/wallet/transactions');
      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        setState(() => _transactions = data['transactions'] ?? []);
      }
    } catch (e) {
      print('Failed to load transactions: $e');
    }
  }

  Future<void> _topup() async {
    final amount = double.tryParse(_topupController.text);
    if (amount == null || amount <= 0) {
      Get.snackbar('Error', 'Please enter valid amount');
      return;
    }

    try {
      final response = await ApiService.instance.post('/mobile/wallet/topup', body: {'amount': amount});
      if (response.success) {
        Get.back();
        Get.snackbar('Success', 'Top-up request submitted', backgroundColor: Colors.green, colorText: Colors.white);
        _loadWalletData();
      }
    } catch (e) {
      Get.snackbar('Error', 'Top-up failed: $e');
    }
  }

  void _showTopupDialog() {
    _topupController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Money'.tr, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: TextFieldThem.buildTextFiled(
          context,
          hintText: 'Amount'.tr,
          controller: _topupController,
          keyBoardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'.tr.toUpperCase(), style: GoogleFonts.poppins()),
          ),
          ButtonThem.buildButton(
            context,
            title: 'Add Money'.tr,
            onPress: () {
              _topup();
              Navigator.pop(context);
            },
            btnWidthRatio: 0.4,
          ),
        ],
      ),
    );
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
          'My Wallet'.tr,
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
                onRefresh: _loadWalletData,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Balance Card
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
                          Text(
                            'Wallet Balance'.tr,
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '\$ ${_balance.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ButtonThem.buildButton(
                            context,
                            title: 'Add Money'.tr,
                            onPress: _showTopupDialog,
                            btnWidthRatio: 1.0,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Transactions Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions'.tr,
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
                    // Transactions List
                    if (_transactions.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.account_balance_wallet_outlined,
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
                                'Your transaction history will appear here'.tr,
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
                      ..._transactions.map((tx) => _buildTransactionTile(tx, themeChange)).toList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTransactionTile(dynamic tx, DarkThemeProvider themeChange) {
    final type = tx['type'] ?? '';
    final amount = double.tryParse(tx['amount'].toString()) ?? 0.0;
    final isCredit = type == 'credit' || type == 'topup';
    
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
          backgroundColor: isCredit ? Colors.green.shade100 : Colors.red.shade100,
          child: Icon(
            isCredit ? Icons.add : Icons.remove,
            color: isCredit ? Colors.green : Colors.red,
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
          '${isCredit ? '+' : '-'}\$ ${amount.toStringAsFixed(2)}',
          style: GoogleFonts.poppins(
            color: isCredit ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
