import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:customer/services/api_service.dart';

class ReferralScreen extends StatefulWidget {
  const ReferralScreen({Key? key}) : super(key: key);

  @override
  State<ReferralScreen> createState() => _ReferralScreenState();
}

class _ReferralScreenState extends State<ReferralScreen> {
  String _myCode = '';
  int _totalReferrals = 0;
  double _totalEarnings = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReferralData();
  }

  Future<void> _loadReferralData() async {
    setState(() => _isLoading = true);
    try {
      final codeResponse = await ApiService.get('/mobile/referrals/my-code');
      final statsResponse = await ApiService.get('/mobile/referrals/stats');
      
      if (codeResponse['success'] && statsResponse['success']) {
        setState(() {
          _myCode = codeResponse['data']['code'] ?? '';
          _totalReferrals = int.tryParse(statsResponse['data']['total_referrals'].toString()) ?? 0;
          _totalEarnings = double.tryParse(statsResponse['data']['total_earnings'].toString()) ?? 0.0;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load referral data');
    }
  }

  void _shareCode() {
    final message = 'Join UnitedCab and get \$30 off your first ride! Use my code: $_myCode\n\nDownload now: https://unitedcab.com/app';
    Share.share(message);
  }

  void _copyCode() {
    Clipboard.setData(ClipboardData(text: _myCode));
    Get.snackbar('Copied', 'Referral code copied to clipboard', backgroundColor: Colors.green, colorText: Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Refer & Earn'), elevation: 0),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReferralData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Hero Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.green.shade600, Colors.teal.shade700]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.card_giftcard, size: 64, color: Colors.white),
                        const SizedBox(height: 16),
                        const Text('Invite Friends, Get Rewarded!', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        const Text('Give \$30, Get \$30', style: TextStyle(color: Colors.white70, fontSize: 16), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Your Code Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Your Referral Code', style: TextStyle(fontSize: 14, color: Colors.grey)),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(_myCode, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2)),
                              Row(
                                children: [
                                  IconButton(onPressed: _copyCode, icon: const Icon(Icons.copy), tooltip: 'Copy'),
                                  IconButton(onPressed: _shareCode, icon: const Icon(Icons.share), tooltip: 'Share'),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 32),
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard('Total Referrals', _totalReferrals.toString(), Icons.people, Colors.blue),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildStatCard('Total Earned', '\$${_totalEarnings.toStringAsFixed(0)}', Icons.monetization_on, Colors.green),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Share Button
                  ElevatedButton.icon(
                    onPressed: _shareCode,
                    icon: const Icon(Icons.share),
                    label: const Text('SHARE WITH FRIENDS'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // How it works
                  const Text('How It Works', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildHowItWorksStep('1', 'Share your code', 'Send your referral code to friends'),
                  _buildHowItWorksStep('2', 'Friend signs up', 'They create account and use your code'),
                  _buildHowItWorksStep('3', 'Both get rewards', 'You both get \$30 credit automatically'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        Expanded(child: Text('Referral rewards are added to your wallet after your friend completes their first ride.', style: TextStyle(fontSize: 13, color: Colors.blue.shade700))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildHowItWorksStep(String number, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundColor: Colors.green, child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(description, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



