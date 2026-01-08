import 'dart:developer';
import 'package:driver/constant/constant.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:get/get.dart';

class DriverOrderSearchController extends GetxController {
  // Search query
  RxString searchQuery = ''.obs;
  
  // Filter options
  RxString selectedStatus = 'all'.obs; // 'all', 'active', 'completed', 'cancelled'
  RxString selectedServiceType = 'all'.obs; // 'all', 'city', 'intercity'
  RxString selectedDateRange = 'all'.obs; // 'all', 'today', 'week', 'month', 'year', 'custom'
  Rx<DateTime?> startDate = Rx<DateTime?>(null);
  Rx<DateTime?> endDate = Rx<DateTime?>(null);
  RxDouble minAmount = 0.0.obs;
  RxDouble maxAmount = 10000.0.obs;
  RxBool hasAmountFilter = false.obs;

  // Results
  RxList<OrderModel> allOrders = <OrderModel>[].obs;
  RxList<OrderModel> filteredOrders = <OrderModel>[].obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  /// Load all orders from API (migrated from Firebase)
  Future<void> loadOrders() async {
    try {
      isLoading.value = true;
      
      final apiService = ApiService.instance;
      final driverId = await apiService.getUserId();
      
      if (driverId == null || driverId.isEmpty) {
        log('⚠️ [DriverOrderSearchController] No driver ID found');
        allOrders.value = [];
        applyFilters();
        return;
      }
      
      // Build query parameters
      final queryParams = <String, String>{
        'driver_id': driverId,
      };
      
      log('🔵 [DriverOrderSearchController] Fetching orders from API for driver: $driverId');
      
      final response = await apiService.get<List<dynamic>>(
        '/orders',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is List) {
            return data;
          }
          return [];
        },
      );
      
      if (response.success && response.data != null) {
        allOrders.value = (response.data as List).map((orderData) {
          try {
            return OrderModel.fromJson(orderData as Map<String, dynamic>);
          } catch (e) {
            log('❌ [DriverOrderSearchController] Error parsing order: $e');
            return null;
          }
        }).whereType<OrderModel>().toList();
        
        log('✅ [DriverOrderSearchController] Loaded ${allOrders.length} orders from API');
      } else {
        log('⚠️ [DriverOrderSearchController] Failed to load orders: ${response.message}');
        allOrders.value = [];
      }
      
      applyFilters();
    } catch (e) {
      log('❌ [DriverOrderSearchController] Error loading orders: $e');
      allOrders.value = [];
    } finally {
      isLoading.value = false;
    }
  }

  /// Set search query
  void setSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }

  /// Set status filter
  void setStatusFilter(String status) {
    selectedStatus.value = status;
    applyFilters();
  }

  /// Set service type filter
  void setServiceTypeFilter(String type) {
    selectedServiceType.value = type;
    applyFilters();
  }

  /// Set date range filter
  void setDateRangeFilter(String range) {
    selectedDateRange.value = range;
    
    final now = DateTime.now();
    switch (range) {
      case 'today':
        startDate.value = DateTime(now.year, now.month, now.day);
        endDate.value = now;
        break;
      case 'week':
        startDate.value = now.subtract(const Duration(days: 7));
        endDate.value = now;
        break;
      case 'month':
        startDate.value = DateTime(now.year, now.month, 1);
        endDate.value = now;
        break;
      case 'year':
        startDate.value = DateTime(now.year, 1, 1);
        endDate.value = now;
        break;
      case 'all':
      default:
        startDate.value = null;
        endDate.value = null;
        break;
    }
    
    applyFilters();
  }

  /// Set custom date range
  void setCustomDateRange(DateTime? start, DateTime? end) {
    startDate.value = start;
    endDate.value = end;
    selectedDateRange.value = 'custom';
    applyFilters();
  }

  /// Set amount range filter
  void setAmountRange(double min, double max) {
    minAmount.value = min;
    maxAmount.value = max;
    hasAmountFilter.value = true;
    applyFilters();
  }

  /// Clear amount filter
  void clearAmountFilter() {
    hasAmountFilter.value = false;
    minAmount.value = 0.0;
    maxAmount.value = 10000.0;
    applyFilters();
  }

  /// Clear all filters
  void clearAllFilters() {
    searchQuery.value = '';
    selectedStatus.value = 'all';
    selectedServiceType.value = 'all';
    selectedDateRange.value = 'all';
    startDate.value = null;
    endDate.value = null;
    hasAmountFilter.value = false;
    minAmount.value = 0.0;
    maxAmount.value = 10000.0;
    applyFilters();
  }

  /// Apply all filters
  void applyFilters() {
    List<OrderModel> filtered = allOrders.toList();

    // Search query filter
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered.where((order) {
        final sourceAddress = order.sourceLocationName?.toLowerCase() ?? '';
        final destinationAddress = order.destinationLocationName?.toLowerCase() ?? '';
        final orderId = order.id?.toLowerCase() ?? '';
        
        return sourceAddress.contains(query) ||
            destinationAddress.contains(query) ||
            orderId.contains(query);
      }).toList();
    }

    // Status filter
    if (selectedStatus.value != 'all') {
      filtered = filtered.where((order) {
        switch (selectedStatus.value) {
          case 'active':
            return order.status == Constant.rideInProgress ||
                   order.status == Constant.rideActive ||
                   order.status == Constant.rideHold ||
                   order.status == Constant.rideHoldAccepted;
          case 'completed':
            return order.status == Constant.rideComplete;
          case 'cancelled':
            return order.status == 'Ride Cancelled';
          default:
            return true;
        }
      }).toList();
    }

    // Service type filter
    if (selectedServiceType.value != 'all') {
      filtered = filtered.where((order) {
        if (selectedServiceType.value == 'city') {
          return order.service?.intercityType != true;
        } else if (selectedServiceType.value == 'intercity') {
          return order.service?.intercityType == true;
        }
        return true;
      }).toList();
    }

    // Date range filter
    if (startDate.value != null && endDate.value != null) {
      filtered = filtered.where((order) {
        if (order.createdDate == null) return false;
        final orderDate = order.createdDate!;
        return orderDate.isAfter(startDate.value!.subtract(const Duration(days: 1))) &&
               orderDate.isBefore(endDate.value!.add(const Duration(days: 1)));
      }).toList();
    }

    // Amount filter
    if (hasAmountFilter.value) {
      filtered = filtered.where((order) {
        final amount = double.tryParse(order.finalRate ?? order.offerRate ?? '0') ?? 0.0;
        return amount >= minAmount.value && amount <= maxAmount.value;
      }).toList();
    }

    // Sort by date (newest first)
    filtered.sort((a, b) {
      if (a.createdDate == null || b.createdDate == null) return 0;
      return b.createdDate!.compareTo(a.createdDate!);
    });

    filteredOrders.value = filtered;
  }

  /// Get filter summary
  String getFilterSummary() {
    final filters = <String>[];
    
    if (selectedStatus.value != 'all') {
      filters.add('Status: ${selectedStatus.value}'.tr);
    }
    if (selectedServiceType.value != 'all') {
      filters.add('Type: ${selectedServiceType.value}'.tr);
    }
    if (selectedDateRange.value != 'all') {
      filters.add('Date: ${selectedDateRange.value}'.tr);
    }
    if (hasAmountFilter.value) {
      filters.add('Amount: ${minAmount.value.toStringAsFixed(0)} - ${maxAmount.value.toStringAsFixed(0)}'.tr);
    }
    
    return filters.isEmpty ? 'No filters'.tr : filters.join(', ');
  }
}

