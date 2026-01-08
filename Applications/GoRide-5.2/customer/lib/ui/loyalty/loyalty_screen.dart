import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('Loyalty Rewards'), elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadLoyaltyData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Points Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.purple.shade600, Colors.deepPurple.shade800]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Your Points', style: TextStyle(color: Colors.white70, fontSize: 14)),
                            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)), child: Text(_tier, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('$_points', style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 16),
                        if (_pointsToNext > 0) ...[
                          LinearProgressIndicator(value: (_points % 1000) / 1000, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.white)),
                          const SizedBox(height: 8),
                          Text('$_pointsToNext points to next tier', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Redeem Options
                  const Text('Redeem Points', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _redeemCard(100, 5.0)),
                      const SizedBox(width: 12),
                      Expanded(child: _redeemCard(250, 15.0)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _redeemCard(500, 35.0)),
                      const SizedBox(width: 12),
                      Expanded(child: _redeemCard(1000, 80.0)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // History
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Points History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(onPressed: () {}, child: const Text('View All')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_transactions.isEmpty)
                    const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No transactions yet', style: TextStyle(color: Colors.grey))))
                  else
                    ..._transactions.take(5).map((tx) => _buildTransactionTile(tx)).toList(),
                ],
              ),
            ),
    );
  }

  Widget _redeemCard(int points, double discount) {
    final canRedeem = _points >= points;
    return Card(
      child: InkWell(
        onTap: canRedeem ? () => _redeemPoints(points, discount) : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('$points pts', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: canRedeem ? Colors.purple : Colors.grey)),
              const SizedBox(height: 4),
              const Icon(Icons.arrow_downward, size: 16, color: Colors.grey),
              const SizedBox(height: 4),
              Text('\$${discount.toStringAsFixed(0)} OFF', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: canRedeem ? Colors.green : Colors.grey)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: canRedeem ? Colors.green.shade100 : Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                child: Text(canRedeem ? 'REDEEM' : 'LOCKED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: canRedeem ? Colors.green.shade800 : Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTile(dynamic tx) {
    final points = int.tryParse(tx['points'].toString()) ?? 0;
    final type = tx['type'] ?? '';
    final isEarned = type == 'earned';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isEarned ? Colors.green.shade100 : Colors.orange.shade100,
          child: Icon(isEarned ? Icons.add : Icons.redeem, color: isEarned ? Colors.green : Colors.orange),
        ),
        title: Text(tx['description'] ?? 'Transaction'),
        subtitle: Text(tx['created_at'] ?? ''),
        trailing: Text(
          '${isEarned ? '+' : '-'}$points pts',
          style: TextStyle(color: isEarned ? Colors.green : Colors.orange, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}


