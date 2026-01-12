import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver/services/api_repository.dart';
import 'package:driver/services/api_service.dart';

class DriverTiersScreen extends StatefulWidget {
  const DriverTiersScreen({Key? key}) : super(key: key);

  @override
  State<DriverTiersScreen> createState() => _DriverTiersScreenState();
}

class _DriverTiersScreenState extends State<DriverTiersScreen> {
  String _currentTier = 'Bronze';
  int _points = 0;
  int _pointsToNext = 0;
  List<dynamic> _badges = [];
  List<dynamic> _allTiers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTierData();
  }

  Future<void> _loadTierData() async {
    setState(() => _isLoading = true);
    try {
      final api = ApiRepository();
      // Use ApiService.instance directly since ApiRepository._api is private
      final apiService = ApiService.instance;
      
      final myTierResponse = await apiService.get<Map<String, dynamic>>(
        '/mobile/driver/my-tier',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      final tiersResponse = await apiService.get<List>(
        '/mobile/driver/tiers',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (myTierResponse.success && myTierResponse.data != null) {
        final data = myTierResponse.data!;
        setState(() {
          _currentTier = data['tier']?.toString() ?? 'Bronze';
          _points = int.tryParse(data['points']?.toString() ?? '0') ?? 0;
          _pointsToNext = int.tryParse(data['points_to_next']?.toString() ?? '0') ?? 0;
          _badges = (data['badges'] as List?) ?? [];
          _allTiers = tiersResponse.success && tiersResponse.data != null ? tiersResponse.data! : [];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Color _getTierColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'bronze': return Colors.brown.shade400;
      case 'silver': return Colors.grey.shade400;
      case 'gold': return Colors.amber.shade600;
      case 'platinum': return Colors.cyan.shade300;
      case 'diamond': return Colors.blue.shade600;
      default: return Colors.grey;
    }
  }

  IconData _getTierIcon(String tier) {
    switch (tier.toLowerCase()) {
      case 'diamond': return Icons.diamond;
      case 'platinum': return Icons.stars;
      case 'gold': return Icons.emoji_events;
      case 'silver': return Icons.military_tech;
      default: return Icons.shield;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver Tiers & Rewards')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadTierData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Current Tier Card
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [_getTierColor(_currentTier), _getTierColor(_currentTier).withOpacity(0.7)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: _getTierColor(_currentTier).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Icon(_getTierIcon(_currentTier), size: 64, color: Colors.white),
                        const SizedBox(height: 16),
                        Text(_currentTier.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 2)),
                        const SizedBox(height: 8),
                        Text('$_points points', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                        if (_pointsToNext > 0) ...[
                          const SizedBox(height: 16),
                          LinearProgressIndicator(value: _points / (_points + _pointsToNext), backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.white)),
                          const SizedBox(height: 8),
                          Text('$_pointsToNext points to next tier', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // My Badges
                  const Text('My Badges', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  if (_badges.isEmpty)
                    const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text('No badges earned yet', style: TextStyle(color: Colors.grey)))))
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _badges.map((badge) => _buildBadgeChip(badge['name'] ?? '', badge['description'] ?? '')).toList(),
                    ),
                  const SizedBox(height: 24),
                  // All Tiers
                  const Text('Tier Benefits', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ..._allTiers.map((tier) => _buildTierCard(tier)).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildBadgeChip(String name, String description) {
    return Tooltip(
      message: description,
      child: Chip(
        avatar: const CircleAvatar(child: Icon(Icons.stars, size: 16)),
        label: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.amber.shade100,
      ),
    );
  }

  Widget _buildTierCard(dynamic tier) {
    final name = tier['name'] ?? '';
    final minPoints = tier['min_points'] ?? 0;
    final benefits = tier['benefits'] ?? '';
    final isCurrent = name.toLowerCase() == _currentTier.toLowerCase();
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: isCurrent ? BorderSide(color: _getTierColor(name), width: 2) : BorderSide.none),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: _getTierColor(name).withOpacity(0.2), shape: BoxShape.circle),
              child: Icon(_getTierIcon(name), color: _getTierColor(name), size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _getTierColor(name))),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)), child: const Text('CURRENT', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
                      ],
                    ],
                  ),
                  Text('$minPoints+ points', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text(benefits, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


