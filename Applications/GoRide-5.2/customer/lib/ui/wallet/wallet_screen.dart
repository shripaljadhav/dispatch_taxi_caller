import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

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
        title: const Text('Add Money'),
        content: TextField(
          controller: _topupController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount',
            prefixText: '\$ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          ElevatedButton(onPressed: _topup, child: const Text('ADD MONEY')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet'), elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadWalletData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Balance Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade700, Colors.blue.shade900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Wallet Balance', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 8),
                        Text('\$ ${_balance.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _showTopupDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('ADD MONEY'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.blue.shade900,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Transactions Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Recent Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () {}, child: const Text('View All')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Transactions List
                  if (_transactions.isEmpty)
                    const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No transactions yet', style: TextStyle(color: Colors.grey))))
                  else
                    ..._transactions.map((tx) => _buildTransactionTile(tx)).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildTransactionTile(dynamic tx) {
    final type = tx['type'] ?? '';
    final amount = double.tryParse(tx['amount'].toString()) ?? 0.0;
    final isCredit = type == 'credit' || type == 'topup';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isCredit ? Colors.green.shade100 : Colors.red.shade100,
          child: Icon(
            isCredit ? Icons.add : Icons.remove,
            color: isCredit ? Colors.green : Colors.red,
          ),
        ),
        title: Text(tx['description'] ?? 'Transaction'),
        subtitle: Text(tx['created_at'] ?? ''),
        trailing: Text(
          '${isCredit ? '+' : '-'}\$ ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: isCredit ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
