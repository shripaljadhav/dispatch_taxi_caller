import 'package:customer/constant/constant.dart';
import 'package:customer/controller/order_search_controller.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/themes/app_colors.dart';
import 'package:customer/themes/button_them.dart';
import 'package:customer/themes/text_field_them.dart';
import 'package:customer/ui/orders/complete_order_screen.dart';
import 'package:customer/ui/orders/order_details_screen.dart';
import 'package:customer/utils/DarkThemeProvider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class OrderSearchScreen extends StatelessWidget {
  const OrderSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX<OrderSearchController>(
      init: OrderSearchController(),
      builder: (controller) {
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
              'Search Orders'.tr,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 20,
              ),
            ),
            actions: [
              if (controller.getFilterSummary() != 'No filters'.tr)
                IconButton(
                  icon: const Icon(Icons.clear_all, color: Colors.white),
                  onPressed: () => controller.clearAllFilters(),
                  tooltip: 'Clear filters'.tr,
                ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Container(
                padding: const EdgeInsets.all(16),
                color: AppColors.primary,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: TextField(
                    controller: TextEditingController(text: controller.searchQuery.value)
                      ..addListener(() {
                        if (controller.searchQuery.value != controller.searchQuery.value) {
                          controller.setSearchQuery(controller.searchQuery.value);
                        }
                      }),
                    onChanged: (value) {
                      controller.setSearchQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search by address, order ID, driver name...'.tr,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: controller.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => controller.setSearchQuery(''),
                            )
                          : IconButton(
                              icon: const Icon(Icons.mic),
                              onPressed: () {
                                // Voice search placeholder
                                Get.snackbar('Voice Search', 'Voice search coming soon!');
                              },
                              tooltip: 'Voice search'.tr,
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ),
              // Filters Section
              Container(
                color: Theme.of(context).colorScheme.background,
                child: Column(
                  children: [
                    // Quick Filters
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        children: [
                          _buildFilterChip(context, controller, 'status', 'all', 'All'.tr),
                          _buildFilterChip(context, controller, 'status', 'active', 'Active'.tr),
                          _buildFilterChip(context, controller, 'status', 'completed', 'Completed'.tr),
                          _buildFilterChip(context, controller, 'status', 'cancelled', 'Cancelled'.tr),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        children: [
                          _buildFilterChip(context, controller, 'type', 'all', 'All Types'.tr),
                          _buildFilterChip(context, controller, 'type', 'city', 'City'.tr),
                          _buildFilterChip(context, controller, 'type', 'intercity', 'Intercity'.tr),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        children: [
                          _buildDateFilterChip(context, controller, 'all', 'All Time'.tr),
                          _buildDateFilterChip(context, controller, 'today', 'Today'.tr),
                          _buildDateFilterChip(context, controller, 'week', 'This Week'.tr),
                          _buildDateFilterChip(context, controller, 'month', 'This Month'.tr),
                          _buildDateFilterChip(context, controller, 'year', 'This Year'.tr),
                          _buildDateFilterChip(context, controller, 'custom', 'Custom'.tr),
                        ],
                      ),
                    ),
                    // Advanced Filters Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              controller.getFilterSummary(),
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.tune),
                            label: Text('Advanced'.tr),
                            onPressed: () => _showAdvancedFilters(context, controller),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Results
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.background,
                  child: controller.isLoading.value
                      ? Constant.loader()
                      : controller.filteredOrders.isEmpty
                          ? _buildEmptyView(context)
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: controller.filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = controller.filteredOrders[index];
                                return _buildOrderCard(context, order, themeChange);
                              },
                            ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(BuildContext context, OrderSearchController controller, String type, String value, String label) {
    bool isSelected = false;
    if (type == 'status') {
      isSelected = controller.selectedStatus.value == value;
    } else if (type == 'type') {
      isSelected = controller.selectedServiceType.value == value;
    }

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (type == 'status') {
            controller.setStatusFilter(value);
          } else if (type == 'type') {
            controller.setServiceTypeFilter(value);
          }
        },
        selectedColor: AppColors.primary,
        labelStyle: GoogleFonts.poppins(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildDateFilterChip(BuildContext context, OrderSearchController controller, String value, String label) {
    final isSelected = controller.selectedDateRange.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          if (value == 'custom') {
            _showDateRangePicker(context, controller);
          } else {
            controller.setDateRangeFilter(value);
          }
        },
        selectedColor: AppColors.primary.withOpacity(0.2),
        labelStyle: GoogleFonts.poppins(
          color: isSelected ? AppColors.primary : Colors.black87,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No orders found'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          Text(
            'Try adjusting your search or filters'.tr,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderModel order, DarkThemeProvider themeChange) {
    final date = order.createdDate;
    final amount = double.tryParse(order.offerRate ?? '0') ?? 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          if (order.status == 'Ride Complete' && order.paymentStatus == true) {
            Get.to(CompleteOrderScreen(), arguments: {'orderModel': order});
          } else {
            Get.to(OrderDetailsScreen(), arguments: {'orderModel': order});
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.sourceLocationName ?? 'Unknown'.tr,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.arrow_downward, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                order.destinationLocationName ?? 'Unknown'.tr,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Constant.amountShow(amount: amount.toStringAsFixed(2)),
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(order.status ?? '').withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          order.status ?? '',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _getStatusColor(order.status ?? ''),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (date != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 6),
                    Text(
                      DateFormat('MMM dd, yyyy • hh:mm a').format(date),
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ride complete':
        return Colors.green;
      case 'ride cancelled':
        return Colors.red;
      case 'ride in progress':
      case 'ride active':
        return Colors.blue;
      case 'ride placed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showDateRangePicker(BuildContext context, OrderSearchController controller) {
    showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: controller.startDate.value != null && controller.endDate.value != null
          ? DateTimeRange(start: controller.startDate.value!, end: controller.endDate.value!)
          : null,
    ).then((range) {
      if (range != null) {
        controller.setCustomDateRange(range.start, range.end);
      }
    });
  }

  void _showAdvancedFilters(BuildContext context, OrderSearchController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _AdvancedFiltersSheet(controller: controller),
    );
  }
}

class _AdvancedFiltersSheet extends StatelessWidget {
  final OrderSearchController controller;

  const _AdvancedFiltersSheet({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Advanced Filters'.tr,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Amount Range'.tr,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Min Amount'.tr,
                    prefixText: Constant.currencyModel?.symbol ?? '\$',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final min = double.tryParse(value) ?? 0.0;
                    controller.setAmountRange(min, controller.maxAmount.value);
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: 'Max Amount'.tr,
                    prefixText: Constant.currencyModel?.symbol ?? '\$',
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    final max = double.tryParse(value) ?? 10000.0;
                    controller.setAmountRange(controller.minAmount.value, max);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ButtonThem.buildBorderButton(
                  context,
                  title: 'Clear Amount Filter'.tr,
                  onPress: () => controller.clearAmountFilter(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ButtonThem.buildButton(
                  context,
                  title: 'Apply'.tr,
                  onPress: () => Get.back(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

