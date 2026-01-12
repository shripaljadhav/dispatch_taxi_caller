import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class LostFoundScreen extends StatefulWidget {
  const LostFoundScreen({Key? key}) : super(key: key);

  @override
  State<LostFoundScreen> createState() => _LostFoundScreenState();
}

class _LostFoundScreenState extends State<LostFoundScreen> {
  List<dynamic> _items = [];
  bool _isLoading = true;
  final _descriptionController = TextEditingController();
  String _selectedCategory = 'phone';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/mobile/lost-items');
      if (response['success']) {
        setState(() {
          _items = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _reportItem() async {
    if (_descriptionController.text.isEmpty) {
      Get.snackbar('Error', 'Please describe the item');
      return;
    }

    try {
      final response = await ApiService.post('/mobile/lost-items/report', {
        'category': _selectedCategory,
        'description': _descriptionController.text,
      });
      if (response['success']) {
        Get.back();
        Get.snackbar('Reported', 'We\'ll contact you if found', backgroundColor: Colors.green, colorText: Colors.white);
        _loadItems();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to report item');
    }
  }

  void _showReportDialog() {
    _descriptionController.clear();
    _selectedCategory = 'phone';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Report Lost Item'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'phone', child: Text('📱 Phone')),
                    DropdownMenuItem(value: 'wallet', child: Text('💳 Wallet')),
                    DropdownMenuItem(value: 'bag', child: Text('👜 Bag')),
                    DropdownMenuItem(value: 'electronics', child: Text('⚡ Electronics')),
                    DropdownMenuItem(value: 'documents', child: Text('📄 Documents')),
                    DropdownMenuItem(value: 'other', child: Text('🔸 Other')),
                  ],
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description', hintText: 'E.g., Black iPhone 13', border: OutlineInputBorder()),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
            ElevatedButton(onPressed: _reportItem, child: const Text('REPORT')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lost & Found')),
      floatingActionButton: FloatingActionButton.extended(onPressed: _showReportDialog, icon: const Icon(Icons.add), label: const Text('Report Item')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700),
                const SizedBox(width: 12),
                Expanded(child: Text('Report items left in your ride. Our team will contact you if found.', style: TextStyle(fontSize: 13, color: Colors.blue.shade700))),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('No reported items', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        itemBuilder: (context, index) => _buildItemCard(_items[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(dynamic item) {
    final category = item['category'] ?? '';
    final description = item['description'] ?? '';
    final status = item['status'] ?? 'reported';
    final createdAt = item['created_at'] ?? '';
    
    final categoryIcons = {'phone': '📱', 'wallet': '💳', 'bag': '👜', 'electronics': '⚡', 'documents': '📄', 'other': '🔸'};
    final statusColors = {'reported': Colors.orange, 'found': Colors.green, 'returned': Colors.blue};
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Text(categoryIcons[category] ?? '🔸', style: const TextStyle(fontSize: 24))),
        title: Text(description, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Reported: $createdAt'),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: statusColors[status]?.withOpacity(0.2) ?? Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
              child: Text(status.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColors[status])),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }
}



