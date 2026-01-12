import 'dart:developer';
import 'dart:io';
import 'package:driver/services/api_service.dart';
import 'package:driver/model/driver_user_model.dart';
import 'package:driver/model/order_model.dart';
import 'package:driver/model/user_model.dart';
import 'package:driver/model/service_model.dart';
import 'package:driver/model/intercity_order_model.dart';
import 'package:driver/model/sos_model.dart';
import 'package:driver/model/order/driverId_accept_reject.dart';
import 'package:driver/model/bank_details_model.dart';
import 'package:driver/model/payment_model.dart';

/// API Repository for Driver App
/// 
/// Replaces FireStoreUtils with clean API-based operations.
/// All data comes from MySQL backend via REST APIs.
class ApiRepository {
  static final ApiRepository _instance = ApiRepository._internal();
  factory ApiRepository() => _instance;
  ApiRepository._internal();

  final ApiService _api = ApiService.instance;

  // ======================
  // DRIVER PROFILE APIs
  // ======================

  /// Get current driver profile
  Future<DriverUserModel?> getCurrentDriver() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/driver/profile',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        return DriverUserModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting current driver: $e');
      return null;
    }
  }

  /// Delete driver account
  Future<bool> deleteAccount(String driverId) async {
    try {
      // Use DELETE HTTP method via ApiService
      final response = await _api.delete<Map<String, dynamic>>(
        '/drivers/$driverId',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error deleting account: $e');
      return false;
    }
  }

  /// Update bank details
  Future<bool> updateBankDetails(Map<String, dynamic> data) async {
    try {
      final response = await _api.put(
        '/mobile/driver/bank-details',
        body: data,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating bank details: $e');
      return false;
    }
  }

  /// Update driver profile (legacy - use updateDriver with driverId)
  @Deprecated('Use updateDriver(String driverId, Map<String, dynamic> driverData) instead')
  Future<bool> updateDriverLegacy(Map<String, dynamic> data) async {
    try {
      final response = await _api.put(
        '/mobile/driver/profile',
        body: data,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating profile: $e');
      return false;
    }
  }

  /// Update online status
  Future<bool> updateOnlineStatus(bool isOnline) async {
    try {
      final response = await _api.put(
        '/mobile/driver/online-status',
        body: {'is_online': isOnline},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating online status: $e');
      return false;
    }
  }

  /// Update driver location
  Future<bool> updateLocation({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await _api.put(
        '/mobile/driver/location',
        body: {
          'current_latitude': latitude,
          'current_longitude': longitude,
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating location: $e');
      return false;
    }
  }

  /// Get wallet balance
  Future<double> getWalletBalance() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/driver/wallet',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        return double.tryParse(response.data!['balance'].toString()) ?? 0.0;
      }
      return 0.0;
    } catch (e) {
      log('❌ [ApiRepository] Error getting wallet balance: $e');
      return 0.0;
    }
  }

  // ======================
  // ORDER APIs
  // ======================

  /// Get nearby orders (available rides)
  Future<List<OrderModel>> getNearbyOrders({
    required double latitude,
    required double longitude,
    required int serviceId,
    double radius = 10.0,
  }) async {
    try {
      final response = await _api.get<List>(
        '/driver/available-orders',
        queryParams: {
          'latitude': latitude.toString(),
          'longitude': longitude.toString(),
          'service_id': serviceId.toString(),
          'radius': radius.toString(),
        },
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!
            .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting nearby orders: $e');
      return [];
    }
  }

  /// Accept an order
  Future<bool> acceptOrder({
    required String orderId,
    double? driverLatitude,
    double? driverLongitude,
  }) async {
    try {
      final response = await _api.post(
        '/mobile/driver/orders/$orderId/accept',
        body: {
          if (driverLatitude != null) 'driver_latitude': driverLatitude,
          if (driverLongitude != null) 'driver_longitude': driverLongitude,
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error accepting order: $e');
      return false;
    }
  }

  /// Reject an order
  Future<bool> rejectOrder({
    required String orderId,
    String? reason,
  }) async {
    try {
      final response = await _api.post(
        '/mobile/driver/orders/$orderId/reject',
        body: {
          if (reason != null) 'rejection_reason': reason,
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error rejecting order: $e');
      return false;
    }
  }

  /// Get order details
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/orders/$orderId',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return OrderModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting order: $e');
      return null;
    }
  }

  /// Mark driver as arrived at pickup
  Future<bool> arriveOrder(String orderId) async {
    try {
      final response = await _api.post(
        '/mobile/driver/orders/$orderId/arrive',
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error marking driver as arrived: $e');
      return false;
    }
  }

  /// Start a ride
  Future<bool> startRide(String orderId, {String? otp}) async {
    try {
      final response = await _api.post(
        '/mobile/driver/orders/$orderId/start',
        body: otp != null ? {'otp': otp} : null,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error starting ride: $e');
      return false;
    }
  }

  /// Complete a ride
  Future<bool> completeRide(String orderId) async {
    try {
      final response = await _api.post(
        '/mobile/driver/orders/$orderId/complete',
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error completing ride: $e');
      return false;
    }
  }

  /// Update order
  Future<bool> updateOrder(String orderId, Map<String, dynamic> orderData) async {
    try {
      final response = await _api.put(
        '/orders/$orderId',
        body: orderData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating order: $e');
      return false;
    }
  }

  /// Update driver profile
  Future<bool> updateDriver(String driverId, Map<String, dynamic> driverData) async {
    try {
      final response = await _api.put(
        '/mobile/driver/profile',
        body: driverData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating driver: $e');
      return false;
    }
  }

  /// Get driver's orders
  Future<List<OrderModel>> getMyOrders({String? status}) async {
    try {
      final response = await _api.get<List>(
        '/mobile/driver/orders',
        queryParams: status != null ? {'status': status} : null,
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!
            .map((json) => OrderModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting orders: $e');
      return [];
    }
  }

  // ======================
  // CUSTOMER APIs
  // ======================

  /// Update customer profile (for review ratings)
  Future<bool> updateCustomer(String customerId, Map<String, dynamic> customerData) async {
    try {
      final response = await _api.put(
        '/customers/$customerId',
        body: customerData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating customer: $e');
      return false;
    }
  }

  // Cache for customer data to avoid repeated API calls
  final Map<String, UserModel> _customerCache = {};
  final Map<String, DateTime> _customerCacheTime = {};
  static const Duration _customerCacheExpiry = Duration(minutes: 5); // Cache for 5 minutes

  /// Get customer details (with caching to avoid repeated calls)
  Future<UserModel?> getCustomer(String customerId) async {
    try {
      // Ensure customerId is a string (handle int conversion)
      final customerIdStr = customerId.toString();
      
      // Check cache first
      if (_customerCache.containsKey(customerIdStr)) {
        final cacheTime = _customerCacheTime[customerIdStr];
        if (cacheTime != null && DateTime.now().difference(cacheTime) < _customerCacheExpiry) {
          log('✅ [ApiRepository] Returning cached customer: $customerIdStr');
          return _customerCache[customerIdStr];
        } else {
          // Cache expired, remove it
          _customerCache.remove(customerIdStr);
          _customerCacheTime.remove(customerIdStr);
        }
      }
      
      final response = await _api.get<Map<String, dynamic>>(
        '/customers/$customerIdStr',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        final customer = UserModel.fromJson(response.data!);
        // Cache the result
        if (customer != null) {
          _customerCache[customerIdStr] = customer;
          _customerCacheTime[customerIdStr] = DateTime.now();
        }
        return customer;
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting customer: $e');
      return null;
    }
  }
  
  /// Clear customer cache (useful when customer data might have changed)
  void clearCustomerCache([String? customerId]) {
    if (customerId != null) {
      _customerCache.remove(customerId);
      _customerCacheTime.remove(customerId);
    } else {
      _customerCache.clear();
      _customerCacheTime.clear();
    }
  }

  // ======================
  // INTERCITY ORDER APIs
  // ======================

  /// Get intercity order by ID
  Future<InterCityOrderModel?> getIntercityOrderById(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/intercity-orders/$orderId',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return InterCityOrderModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting intercity order: $e');
      return null;
    }
  }

  /// Update intercity order
  Future<bool> updateIntercityOrder(String orderId, Map<String, dynamic> orderData) async {
    try {
      final response = await _api.put(
        '/mobile/intercity-orders/$orderId',
        body: orderData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating intercity order: $e');
      return false;
    }
  }

  /// Get intercity first order status
  Future<bool> getIntercityFirstOrder(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/intercity-orders/$orderId/first-order',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success && (response.data?['is_first_order'] == true);
    } catch (e) {
      log('❌ [ApiRepository] Error checking first order: $e');
      return false;
    }
  }

  /// Update intercity referral amount
  Future<bool> updateIntercityReferralAmount(String orderId) async {
    try {
      final response = await _api.post(
        '/mobile/intercity-orders/$orderId/referral',
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating referral amount: $e');
      return false;
    }
  }

  // ======================
  // WALLET APIs
  // ======================

  /// Create wallet transaction
  Future<bool> createWalletTransaction(Map<String, dynamic> transactionData) async {
    try {
      final response = await _api.post(
        '/mobile/driver/wallet/transactions',
        body: transactionData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error creating wallet transaction: $e');
      return false;
    }
  }

  /// Get first order status
  Future<bool> getFirstOrder(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/orders/$orderId/first-order',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success && (response.data?['is_first_order'] == true);
    } catch (e) {
      log('❌ [ApiRepository] Error checking first order: $e');
      return false;
    }
  }

  /// Update referral amount
  Future<bool> updateReferralAmount(String orderId) async {
    try {
      final response = await _api.post(
        '/orders/$orderId/referral',
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating referral amount: $e');
      return false;
    }
  }

  /// Update driver wallet balance
  Future<bool> updateDriverWallet(double amount) async {
    try {
      final response = await _api.put(
        '/mobile/driver/wallet',
        body: {'amount': amount},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating driver wallet: $e');
      return false;
    }
  }

  // ======================
  // CHAT APIs
  // ======================

  /// Get chat messages for an order
  Future<List<Map<String, dynamic>>> getChatMessages(String orderId) async {
    try {
      final response = await _api.get<List>(
        '/orders/$orderId/messages',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting chat messages: $e');
      return [];
    }
  }

  /// Send a chat message
  Future<Map<String, dynamic>?> sendChatMessage({
    required String orderId,
    required String message,
    required int senderId,
    required String senderType,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    try {
      final response = await _api.post<Map<String, dynamic>>(
        '/orders/$orderId/messages',
        body: {
          'message': message,
          'sender_id': senderId,
          'sender_type': senderType,
          'message_type': messageType,
          if (mediaUrl != null) 'media_url': mediaUrl,
        },
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      if (response.success && response.data != null) {
        return response.data;
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error sending message: $e');
      return null;
    }
  }

  // ======================
  // EARNINGS & ANALYTICS
  // ======================

  /// Get earnings
  Future<Map<String, dynamic>> getEarnings({
    String? startDate,
    String? endDate,
  }) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/driver/earnings',
        queryParams: {
          if (startDate != null) 'start_date': startDate,
          if (endDate != null) 'end_date': endDate,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        return response.data!;
      }
      return {};
    } catch (e) {
      log('❌ [ApiRepository] Error getting earnings: $e');
      return {};
    }
  }

  // ======================
  // SERVICES
  // ======================

  /// Get all services
  Future<List<ServiceModel>> getServices() async {
    try {
      final response = await _api.get<List>(
        '/services',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!
            .map((json) => ServiceModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting services: $e');
      return [];
    }
  }

  // ======================
  // PAYMENT APIs
  // ======================

  /// Get payment settings
  Future<PaymentModel?> getPayment() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/payment-settings',
        requireAuth: false,
        parser: (data) => data as Map<String, dynamic>,
      );
      if (response.success && response.data != null) {
        return PaymentModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting payment settings: $e');
      return null;
    }
  }

  // ======================
  // SOS APIs
  // ======================

  /// Get SOS request for an order
  Future<SosModel?> getSOS(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/orders/$orderId/sos',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      if (response.success && response.data != null) {
        return SosModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting SOS: $e');
      return null;
    }
  }

  /// Create/Update SOS request
  Future<bool> setSOS(SosModel sosModel) async {
    try {
      final response = await _api.post(
        '/orders/${sosModel.orderId}/sos',
        body: sosModel.toJson(),
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error setting SOS: $e');
      return false;
    }
  }

  /// Get driver acceptance status for an order
  Future<DriverIdAcceptReject?> getAcceptedOrders(String orderId, String driverId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/orders/$orderId/driver-acceptance/$driverId',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      if (response.success && response.data != null) {
        return DriverIdAcceptReject.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting accepted orders: $e');
      return null;
    }
  }

  /// Get driver acceptance status for an intercity order
  Future<DriverIdAcceptReject?> getInterCItyAcceptedOrders(String orderId, String driverId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/intercity-orders/$orderId/driver-acceptance/$driverId',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      if (response.success && response.data != null) {
        return DriverIdAcceptReject.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting intercity accepted orders: $e');
      return null;
    }
  }

  // ======================
  // UPLOAD APIs
  // ======================

  /// Upload image (base64)
  Future<String?> uploadImageBase64({
    required String base64Image,
    String folder = 'images',
  }) async {
    try {
      final response = await _api.post<Map<String, dynamic>>(
        '/upload/image-base64',
        body: {
          'image': base64Image,
          'folder': folder,
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      
      if (response.success && response.data != null) {
        return response.data!['data']?['url'] as String?;
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error uploading image: $e');
      return null;
    }
  }

  // ======================
  // ADDITIONAL METHODS
  // ======================

  /// Get driver by ID
  Future<DriverUserModel?> getDriverById(String driverId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/drivers/$driverId',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return DriverUserModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting driver by ID: $e');
      return null;
    }
  }

  /// Get customer by ID (alias for getCustomer)
  Future<UserModel?> getCustomerById(String customerId) async {
    return getCustomer(customerId);
  }

  /// Get bank details
  Future<BankDetailsModel?> getBankDetails() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/driver/bank-details',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return BankDetailsModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting bank details: $e');
      return null;
    }
  }

  /// Accept intercity ride
  Future<bool> acceptIntercityRide({
    required String orderId,
    double? driverLatitude,
    double? driverLongitude,
  }) async {
    try {
      final response = await _api.post(
        '/mobile/driver/intercity-orders/$orderId/accept',
        body: {
          if (driverLatitude != null) 'driver_latitude': driverLatitude.toString(),
          if (driverLongitude != null) 'driver_longitude': driverLongitude.toString(),
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error accepting intercity ride: $e');
      return false;
    }
  }

  /// Update driver location
  Future<bool> updateDriverLocation({
    required double latitude,
    required double longitude,
  }) async {
    return updateLocation(latitude: latitude, longitude: longitude);
  }

  /// Get review by order ID (for driver)
  Future<Map<String, dynamic>?> getReviewByOrderId(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/driver/orders/$orderId/review', // Use driver-specific route
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!;
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting review by order ID: $e');
      return null;
    }
  }

  /// Get subscription plan by ID
  Future<Map<String, dynamic>?> getSubscriptionPlanById(String planId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/subscription-plans/$planId',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!;
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting subscription plan: $e');
      return null;
    }
  }

  /// Get all subscription plans
  Future<List<Map<String, dynamic>>> getAllSubscriptionPlans() async {
    try {
      final response = await _api.get<List>(
        '/subscription-plans',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting subscription plans: $e');
      return [];
    }
  }

  /// Create subscription transaction
  Future<bool> createSubscriptionTransaction(Map<String, dynamic> transactionData) async {
    try {
      final response = await _api.post(
        '/subscription-transactions',
        body: transactionData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error creating subscription transaction: $e');
      return false;
    }
  }

  /// Get subscription history
  Future<List<Map<String, dynamic>>> getSubscriptionHistory() async {
    try {
      final response = await _api.get<List>(
        '/mobile/driver/subscription-history',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting subscription history: $e');
      return [];
    }
  }

  /// Get zones
  Future<List<Map<String, dynamic>>> getZones() async {
    try {
      final response = await _api.get<List>(
        '/zones',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting zones: $e');
      return [];
    }
  }

  /// Get driver rules
  Future<List<Map<String, dynamic>>> getDriverRules() async {
    try {
      final response = await _api.get<List>(
        '/driver-rules',
        requireAuth: false,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            // If data is a list, return it
            if (data['data'] is List) {
              return data['data'] as List;
            }
            // If data is a map, wrap it in a list
            if (data['data'] is Map) {
              return [data['data'] as Map<String, dynamic>];
            }
          }
          // If data is already a list, return it
          if (data is List) {
            return data;
          }
          // If data is a map, wrap it in a list
          if (data is Map) {
            return [data as Map<String, dynamic>];
          }
          return [];
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting driver rules: $e');
      return [];
    }
  }

  /// Get wallet transactions
  Future<List<Map<String, dynamic>>> getWalletTransactions({
    String? userId,
    String? userType,
    String? startDate,
    int perPage = 50,
  }) async {
    try {
      final queryParams = <String, String>{
        'per_page': perPage.toString(),
      };
      if (userId != null) queryParams['user_id'] = userId;
      if (userType != null) queryParams['user_type'] = userType;
      if (startDate != null) queryParams['start_date'] = startDate;

      final response = await _api.get<List>(
        '/wallet-transactions',
        queryParams: queryParams,
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return data as List;
        },
      );
      
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting wallet transactions: $e');
      return [];
    }
  }

  /// Update wallet balance
  Future<bool> updateWalletBalance(double amount) async {
    try {
      final response = await _api.put(
        '/mobile/driver/wallet',
        body: {'amount': amount.toString()},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating wallet balance: $e');
      return false;
    }
  }

  /// Submit review
  Future<bool> submitReview(Map<String, dynamic> reviewData) async {
    try {
      final response = await _api.post(
        '/mobile/driver/review',
        body: reviewData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error submitting review: $e');
      return false;
    }
  }

  /// Create withdraw request
  Future<bool> createWithdrawRequest(Map<String, dynamic> requestData) async {
    try {
      final response = await _api.post(
        '/mobile/driver/withdraw-request',
        body: requestData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error creating withdraw request: $e');
      return false;
    }
  }

  /// Get withdraw requests
  Future<List<Map<String, dynamic>>> getWithdrawRequests() async {
    try {
      final response = await _api.get<List<Map<String, dynamic>>>(
        '/mobile/driver/withdraw-requests',
        requireAuth: true,
      );
      if (response.success && response.data != null) {
        return response.data!.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting withdraw requests: $e');
      return [];
    }
  }

  /// Upload file (placeholder - implement when ApiService.uploadFile is available)
  Future<String?> uploadFile(File file, {String? path}) async {
    try {
      // TODO: Implement file upload when ApiService.uploadFile is available
      log('⚠️ [ApiRepository] uploadFile not yet implemented');
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error uploading file: $e');
      return null;
    }
  }
}


