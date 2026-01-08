import 'dart:developer';
// import 'package:cloud_firestore/cloud_firestore.dart'; // Removed
import 'package:customer/constant/show_toast_dialog.dart';
import 'package:customer/model/wallet_transaction_model.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/services/api_repository.dart';
import 'package:customer/services/auth_service.dart';
import 'package:get/get.dart';

class EnhancedWalletController extends GetxController {
  final ApiService _apiService = ApiService.instance;
  final ApiRepository _api = ApiRepository();

  RxString walletBalance = '0.0'.obs;
  RxList<WalletTransactionModel> transactions = <WalletTransactionModel>[].obs;
  RxBool isLoading = false.obs;
  RxString selectedFilter = 'all'.obs; // 'all', 'credit', 'debit', 'topup', 'ride'
  RxString selectedPeriod = 'all'.obs; // 'all', 'today', 'week', 'month', 'year'

  // Quick top-up amounts
  final List<String> quickAmounts = ['50', '100', '200', '500', '1000', '2000'];

  @override
  void onInit() {
    super.onInit();
    loadWalletData();
  }

  /// Load wallet balance and transactions
  Future<void> loadWalletData() async {
    await Future.wait([
      loadWalletBalance(),
      loadTransactions(),
    ]);
  }

  /// Load wallet balance
  Future<void> loadWalletBalance() async {
    try {
      final balance = await _api.getWalletBalance();
      walletBalance.value = balance.toStringAsFixed(2);
    } catch (e) {
      log('Error loading wallet balance: $e');
      walletBalance.value = '0.0';
    }
  }

  /// Load transactions from API
  Future<void> loadTransactions() async {
    try {
      isLoading.value = true;
      
      final userId = await ApiService.instance.getUserId();
      if (userId == null || userId.isEmpty) {
        log('Error: No user ID found');
        transactions.value = [];
        return;
      }
      
      // Build query params
      final queryParams = <String, String>{
        'user_id': userId,
        'user_type': 'customer',
        'per_page': '50',
      };

      // Add date filter if period is selected
      if (selectedPeriod.value != 'all') {
        final now = DateTime.now();
        DateTime startDate;
        switch (selectedPeriod.value) {
          case 'today':
            startDate = DateTime(now.year, now.month, now.day);
            break;
          case 'week':
            startDate = now.subtract(const Duration(days: 7));
            break;
          case 'month':
            startDate = DateTime(now.year, now.month, 1);
            break;
          case 'year':
            startDate = DateTime(now.year, 1, 1);
            break;
          default:
            startDate = DateTime(2020, 1, 1);
        }
        queryParams['start_date'] = startDate.toIso8601String().split('T')[0];
      }

      final response = await _apiService.get<List<WalletTransactionModel>>(
        '/wallet-transactions',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data.map<WalletTransactionModel>((e) {
              final json = e as Map<String, dynamic>;
              // Convert API format to WalletTransactionModel format
              return WalletTransactionModel(
                id: json['id']?.toString(),
                amount: json['amount']?.toString(),
                createdDate: json['created_at'] != null 
                    ? DateTime.parse(json['created_at'])
                    : null,
                userId: json['user_id']?.toString(),
                transactionId: json['transaction_id']?.toString(),
                paymentType: json['payment_type']?.toString() ?? json['payment_method']?.toString(),
                note: json['note']?.toString(),
                orderType: json['order_type']?.toString(),
                userType: json['user_type']?.toString(),
              );
            }).toList();
          }
          return <WalletTransactionModel>[];
        },
      );

      if (response.success && response.data != null) {
        transactions.assignAll(response.data!);
      } else {
        transactions.value = [];
      }
    } catch (e) {
      log('Error loading transactions: $e');
      transactions.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Change filter
  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }

  /// Change period
  void changePeriod(String period) {
    selectedPeriod.value = period;
    loadTransactions();
  }

  /// Get filtered transactions
  List<WalletTransactionModel> getFilteredTransactions() {
    List<WalletTransactionModel> filtered = transactions.toList();

    // Apply type filter
    if (selectedFilter.value == 'credit') {
      filtered = filtered.where((t) {
        final amount = double.tryParse(t.amount ?? '0') ?? 0;
        return amount > 0;
      }).toList();
    } else if (selectedFilter.value == 'debit') {
      filtered = filtered.where((t) {
        final amount = double.tryParse(t.amount ?? '0') ?? 0;
        return amount < 0;
      }).toList();
    } else if (selectedFilter.value == 'topup') {
      filtered = filtered.where((t) => t.note?.toLowerCase().contains('topup') == true).toList();
    } else if (selectedFilter.value == 'ride') {
      filtered = filtered.where((t) => 
        t.orderType == 'city' || t.orderType == 'intercity'
      ).toList();
    }

    return filtered;
  }

  /// Get total credit amount
  double getTotalCredit() {
    return getFilteredTransactions()
        .where((t) {
          final amount = double.tryParse(t.amount ?? '0') ?? 0;
          return amount > 0;
        })
        .fold(0.0, (sum, t) => sum + (double.tryParse(t.amount ?? '0') ?? 0));
  }

  /// Get total debit amount
  double getTotalDebit() {
    return getFilteredTransactions()
        .where((t) {
          final amount = double.tryParse(t.amount ?? '0') ?? 0;
          return amount < 0;
        })
        .fold(0.0, (sum, t) => sum + (double.tryParse(t.amount ?? '0') ?? 0).abs());
  }

  /// Set quick amount
  void setQuickAmount(String amount) {
    // This will be used by the wallet screen to set the amount
    // The actual top-up will be handled by the existing WalletController
  }
}

