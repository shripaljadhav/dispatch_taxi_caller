import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:customer/services/api_service.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:provider/provider.dart';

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
          'Promo Codes'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Apply Code Section
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.primary.withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Have a promo code?'.tr,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFieldThem.buildTextFiledWithPrefixIcon(
                        context,
                        hintText: 'Enter code'.tr,
                        controller: _codeController,
                        prefix: const Icon(Icons.local_offer, color: AppColors.primary),
                        keyBoardType: TextInputType.text,
                        inputFormatters: [UpperCaseTextFormatter()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ButtonThem.buildButton(
                      context,
                      title: 'Apply'.tr,
                      onPress: () => _validateCode(_codeController.text),
                      btnWidthRatio: 0.3,
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Available Codes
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
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Available Offers'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _loadAvailableCodes,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text('Refresh'.tr),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _promoCodes.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.local_offer_outlined,
                                      size: 64,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      'No promo codes available'.tr,
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[600],
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Check back later for new offers'.tr,
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: _loadAvailableCodes,
                                child: ListView.builder(
                                  padding: const EdgeInsets.all(16),
                                  itemCount: _promoCodes.length,
                                  itemBuilder: (context, index) => _buildPromoCard(_promoCodes[index], themeChange),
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
  }

  Widget _buildPromoCard(dynamic promo, DarkThemeProvider themeChange) {
    final code = promo['code'] ?? '';
    final description = promo['description'] ?? '';
    final discountType = promo['discount_type'] ?? 'fixed';
    final discountValue = double.tryParse(promo['discount_value'].toString()) ?? 0;
    final minAmount = double.tryParse(promo['min_order_amount'].toString()) ?? 0;
    final validUntil = promo['valid_until'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
        onTap: () {
          _codeController.text = code;
          _validateCode(code);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.local_offer,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      code,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.poppins(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        Chip(
                          label: Text(
                            discountType == 'percentage' 
                                ? '$discountValue% OFF' 
                                : '\$$discountValue OFF',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          backgroundColor: Colors.green.shade100,
                          labelStyle: TextStyle(color: Colors.green.shade900),
                          padding: EdgeInsets.zero,
                        ),
                        if (minAmount > 0)
                          Chip(
                            label: Text(
                              'Min \$$minAmount',
                              style: GoogleFonts.poppins(fontSize: 12),
                            ),
                            backgroundColor: Colors.orange.shade100,
                            labelStyle: TextStyle(color: Colors.orange.shade900),
                            padding: EdgeInsets.zero,
                          ),
                      ],
                    ),
                    if (validUntil.isNotEmpty)
                      Text(
                        'Valid until: $validUntil'.tr,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey[400],
                size: 16,
              ),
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


