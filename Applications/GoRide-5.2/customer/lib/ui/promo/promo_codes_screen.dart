import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';

class PromoCodesScreen extends StatefulWidget {
  const PromoCodesScreen({Key? key}) : super(key: key);

  @override
  State<PromoCodesScreen> createState() => _PromoCodesScreenState();
}

class _PromoCodesScreenState extends State<PromoCodesScreen> {
  final _codeController = TextEditingController();
  List<dynamic> _promoCodes = [];
  bool _isLoading = true;
  String? _validatedCode;
  double? _discountAmount;

  @override
  void initState() {
    super.initState();
    _loadAvailableCodes();
  }

  Future<void> _loadAvailableCodes() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/mobile/promo-codes/available');
      if (response['success']) {
        setState(() {
          _promoCodes = response['data'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Get.snackbar('Error', 'Failed to load promo codes');
    }
  }

  Future<void> _validateCode(String code) async {
    if (code.trim().isEmpty) {
      Get.snackbar('Error', 'Please enter a promo code');
      return;
    }

    try {
      final response = await ApiService.post('/mobile/promo-codes/validate', {'code': code.trim().toUpperCase()});
      if (response['success']) {
        setState(() {
          _validatedCode = code.toUpperCase();
          _discountAmount = double.tryParse(response['data']['discount_amount'].toString());
        });
        Get.back(result: {'code': _validatedCode, 'discount': _discountAmount});
        Get.snackbar('Success', 'Promo code applied!', backgroundColor: Colors.green, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar('Error', 'Invalid or expired promo code');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Promo Codes'), elevation: 0),
      body: Column(
        children: [
          // Apply Code Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Have a promo code?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        decoration: InputDecoration(
                          hintText: 'Enter code',
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          prefixIcon: const Icon(Icons.local_offer),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [UpperCaseTextFormatter()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () => _validateCode(_codeController.text),
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                      child: const Text('APPLY'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Available Codes
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Available Offers', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(onPressed: _loadAvailableCodes, icon: const Icon(Icons.refresh, size: 16), label: const Text('Refresh')),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _promoCodes.isEmpty
                    ? const Center(child: Text('No promo codes available', style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _promoCodes.length,
                        itemBuilder: (context, index) => _buildPromoCard(_promoCodes[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCard(dynamic promo) {
    final code = promo['code'] ?? '';
    final description = promo['description'] ?? '';
    final discountType = promo['discount_type'] ?? 'fixed';
    final discountValue = double.tryParse(promo['discount_value'].toString()) ?? 0;
    final minAmount = double.tryParse(promo['min_order_amount'].toString()) ?? 0;
    final validUntil = promo['valid_until'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: InkWell(
        onTap: () {
          _codeController.text = code;
          _validateCode(code);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(colors: [Colors.purple.shade50, Colors.blue.shade50]),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                child: Icon(Icons.local_offer, color: Colors.purple.shade700, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(code, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purple.shade900)),
                    const SizedBox(height: 4),
                    Text(description, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          label: Text(discountType == 'percentage' ? '$discountValue% OFF' : '\$$discountValue OFF'),
                          backgroundColor: Colors.green.shade100,
                          labelStyle: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 12),
                          padding: EdgeInsets.zero,
                        ),
                        if (minAmount > 0)
                          Chip(
                            label: Text('Min \$$minAmount'),
                            backgroundColor: Colors.orange.shade100,
                            labelStyle: TextStyle(color: Colors.orange.shade900, fontSize: 12),
                            padding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                    if (validUntil.isNotEmpty) Text('Valid until: $validUntil', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey.shade400, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(text: newValue.text.toUpperCase(), selection: newValue.selection);
  }
}


