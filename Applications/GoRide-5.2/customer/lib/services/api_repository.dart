import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:customer/model/banner_model.dart';
import 'package:customer/model/coupon_model.dart';
import 'package:customer/model/driver_user_model.dart';
import 'package:customer/model/intercity_order_model.dart';
import 'package:customer/model/order/driverId_accept_reject.dart';
import 'package:customer/model/order_model.dart';
import 'package:customer/model/payment_model.dart';
import 'package:customer/model/referral_model.dart';
import 'package:customer/model/service_model.dart';
import 'package:customer/model/api/service_api_model.dart';
import 'package:customer/model/sos_model.dart';
import 'package:customer/model/user_model.dart';
import 'package:customer/model/zone_model.dart';
import 'package:customer/services/api_service.dart';

import '../model/faq_model.dart';
import '../model/review_model.dart';
import '../model/wallet_transaction_model.dart';

/// API Repository
///
/// Replaces FireStoreUtils with clean API-based operations.
/// All data comes from MySQL backend via REST APIs.
class ApiRepository {
  static final ApiRepository _instance = ApiRepository._internal();
  factory ApiRepository() => _instance;
  ApiRepository._internal();

  final ApiService _api = ApiService.instance;

  // ======================
  // USER / CUSTOMER APIs
  // ======================

  /// Get current user profile
  Future<UserModel?> getCurrentUser() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/customer/profile',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        return UserModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting current user: $e');
      return null;
    }
  }

  /// Get customer profile by ID
  Future<UserModel?> getCustomer(String customerId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/customers/$customerId',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
      );

      if (response.success && response.data != null) {
        return UserModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting customer: $e');
      return null;
    }
  }

  /// Delete user account
  Future<bool> deleteAccount(String userId) async {
    try {
      // Use DELETE HTTP method via ApiService
      final response = await _api.delete<Map<String, dynamic>>(
        '/customers/$userId',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error deleting account: $e');
      return false;
    }
  }

  /// Update user profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      // Convert DateTime objects to ISO8601 strings for JSON encoding
      final sanitizedData = _sanitizeDataForJson(data);
      
      final response = await _api.put(
        '/mobile/customer/profile',
        body: sanitizedData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating profile: $e');
      return false;
    }
  }

  /// Helper method to convert DateTime objects to ISO8601 strings recursively
  Map<String, dynamic> _sanitizeDataForJson(Map<String, dynamic> data) {
    final Map<String, dynamic> sanitized = {};
    data.forEach((key, value) {
      if (value is DateTime) {
        sanitized[key] = value.toIso8601String();
      } else if (value is Map) {
        sanitized[key] = _sanitizeDataForJson(Map<String, dynamic>.from(value));
      } else if (value is List) {
        sanitized[key] = value.map((item) {
          if (item is DateTime) {
            return item.toIso8601String();
          } else if (item is Map) {
            return _sanitizeDataForJson(Map<String, dynamic>.from(item));
          }
          return item;
        }).toList();
      } else {
        sanitized[key] = value;
      }
    });
    return sanitized;
  }

  /// Create wallet transaction
  Future<bool> createWalletTransaction(dynamic transactionData) async {
    try {
      Map<String, dynamic> data;
      if (transactionData is Map<String, dynamic>) {
        data = transactionData;
      } else {
        // Assume it's a WalletTransactionModel
        data = {
          'amount': transactionData.amount?.toString(),
          'user_id': transactionData.userId?.toString(),
          'transaction_id': transactionData.transactionId?.toString(),
          'payment_type': transactionData.paymentType?.toString(),
          'note': transactionData.note?.toString(),
          'order_type': transactionData.orderType?.toString(),
          'user_type': transactionData.userType?.toString(),
          if (transactionData.createdDate != null)
            'created_at': transactionData.createdDate is DateTime
                ? transactionData.createdDate.toIso8601String()
                : transactionData.createdDate.toString(),
        };
      }

      final response = await _api.post(
        '/wallet-transactions',
        body: data,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error creating wallet transaction: $e');
      return false;
    }
  }

  /// Update driver wallet balance
  Future<bool> updateDriverWalletBalance(String driverId, double amount) async {
    try {
      final response = await _api.put(
        '/mobile/driver/wallet/update',
        body: {
          'driver_id': driverId,
          'amount': amount.toString(),
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating driver wallet balance: $e');
      return false;
    }
  }

  /// Update user wallet balance
  Future<bool> updateUserWallet(double amount) async {
    try {
      final response = await _api.put(
        '/mobile/customer/wallet',
        body: {'amount': amount},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating wallet: $e');
      return false;
    }
  }

  /// Get wallet balance
  Future<double> getWalletBalance() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/wallet/balance',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        // Handle different response formats
        if (response.data!['balance'] != null) {
          return double.tryParse(response.data!['balance'].toString()) ?? 0.0;
        } else if (response.data!['data'] != null && response.data!['data']['balance'] != null) {
          return double.tryParse(response.data!['data']['balance'].toString()) ?? 0.0;
        }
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

  /// Create a new order
  Future<OrderModel?> createOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _api.post<Map<String, dynamic>>(
        '/orders',
        body: orderData,
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        return OrderModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error creating order: $e');
      return null;
    }
  }

  /// Get intercity order by ID
  Future<InterCityOrderModel?> getIntercityOrderById(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/intercity-orders/$orderId',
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

  /// Get order by ID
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

  /// Get user's orders
  Future<List<OrderModel>> getMyOrders({String? status}) async {
    try {
      final response = await _api.get<List>(
        '/mobile/customer/orders',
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

  /// Cancel an order
  Future<bool> cancelOrder(String orderId, String reason) async {
    try {
      final response = await _api.post(
        '/orders/$orderId/cancel',
        body: {
          'cancellation_reason': reason,
          'cancelled_by': 'customer',
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error cancelling order: $e');
      return false;
    }
  }

  /// Update order
  Future<bool> updateOrder(
      String orderId, Map<String, dynamic> orderData) async {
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

  // ======================
  // INTERCITY ORDER APIs
  // ======================

  /// Get intercity orders
  Future<List<InterCityOrderModel>> getIntercityOrders({
    required String userId,
    List<String>? statuses,
    bool? paymentStatus,
  }) async {
    try {
      final queryParams = <String, dynamic>{'user_id': userId};
      if (statuses != null && statuses.isNotEmpty) {
        queryParams['statuses'] = statuses.join(',');
      }
      if (paymentStatus != null) {
        queryParams['payment_status'] = paymentStatus;
      }

      final response = await _api.get<List>(
        '/mobile/customer/intercity-orders',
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
        return response.data!
            .map((json) => InterCityOrderModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting intercity orders: $e');
      return [];
    }
  }

  /// Create intercity order
  Future<bool> createIntercityOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await _api.post(
        '/intercity-orders',
        body: orderData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error creating intercity order: $e');
      return false;
    }
  }

  /// Check intercity payment status
  Future<bool> paymentStatusCheckIntercity() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/intercity-orders/payment-status-check',
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success && (response.data?['has_unpaid_orders'] == true);
    } catch (e) {
      log('❌ [ApiRepository] Error checking payment status: $e');
      return false;
    }
  }

  /// Update intercity order
  Future<bool> updateIntercityOrder(
      String orderId, Map<String, dynamic> orderData) async {
    try {
      final response = await _api.put(
        '/intercity-orders/$orderId',
        body: orderData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating intercity order: $e');
      return false;
    }
  }

  // ======================
  // DRIVER APIs
  // ======================

  /// Get nearby drivers
  Future<List<DriverUserModel>> getNearbyDrivers({
    required double latitude,
    required double longitude,
    required int serviceId,
    double radius = 10.0,
  }) async {
    try {
      final response = await _api.get<List>(
        '/drivers/nearby',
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
            .map((json) =>
                DriverUserModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting nearby drivers: $e');
      return [];
    }
  }

  /// Get driver details
  Future<DriverUserModel?> getDriver(String driverId) async {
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
      log('❌ [ApiRepository] Error getting driver: $e');
      return null;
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

  /// Mark all messages as read
  Future<bool> markChatAsRead({
    required String orderId,
    required int userId,
    required String userType,
  }) async {
    try {
      final response = await _api.put(
        '/orders/$orderId/messages/read-all',
        body: {
          'sender_id': userId,
          'sender_type': userType,
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error marking messages as read: $e');
      return false;
    }
  }

  // ======================
  // SERVICES & ZONES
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
        // Use ServiceApiModel to properly parse API response, then convert to ServiceModel
        return response.data!
            .map((json) {
              try {
                final apiModel = ServiceApiModel.fromJson(json as Map<String, dynamic>);
                return apiModel.toServiceModel();
              } catch (e) {
                log('⚠️ [ApiRepository] Error parsing service, trying direct conversion: $e');
                // Fallback to direct conversion
                return ServiceModel.fromJson(json as Map<String, dynamic>);
              }
            })
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting services: $e');
      return [];
    }
  }

  /// Get all zones
  Future<List<ZoneModel>> getZones() async {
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
        return response.data!
            .map((json) => ZoneModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting zones: $e');
      return [];
    }
  }

  // ======================
  // COUPONS
  // ======================

  /// Get all available coupons
  Future<List<CouponModel>> getCoupons() async {
    try {
      final response = await _api.get<List>(
        '/coupons',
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
            .map((json) => CouponModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting coupons: $e');
      return [];
    }
  }

  /// Validate a coupon code
  Future<CouponModel?> validateCoupon(String code) async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/validate-coupon',
        queryParams: {'code': code},
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );

      if (response.success && response.data != null) {
        return CouponModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error validating coupon: $e');
      return null;
    }
  }

  // ======================
  // FAQ
  // ======================

  /// Get FAQ list
  Future<List<FaqModel>> getFaqs() async {
    try {
      final response = await _api.get<List>(
        '/faqs',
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
            .map((json) => FaqModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting FAQs: $e');
      return [];
    }
  }

  // ======================
  // RATINGS & REVIEWS
  // ======================

  /// Update driver profile (for review ratings)
  Future<bool> updateDriver(
      String driverId, Map<String, dynamic> driverData) async {
    try {
      final response = await _api.put(
        '/drivers/$driverId',
        body: driverData,
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating driver: $e');
      return false;
    }
  }

  /// Submit a review
  Future<bool> submitReview({
    required String orderId,
    required int driverId,
    required double rating,
    required String comment,
  }) async {
    try {
      final response = await _api.post(
        '/reviews',
        body: {
          'order_id': orderId,
          'driver_id': driverId,
          'rating': rating,
          'comment': comment,
          'order_type': 'ride',
        },
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error submitting review: $e');
      return false;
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
  Future<DriverIdAcceptReject?> getAcceptedOrders(
      String orderId, String driverId) async {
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
  Future<DriverIdAcceptReject?> getInterCItyAcceptedOrders(
      String orderId, String driverId) async {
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
  // REFERRAL APIs
  // ======================

  /// Validate referral code format (client-side validation)
  /// Note: Full validation happens when applying the code via addReferral()
  /// This is a basic format check - the backend will validate the code when applying
  bool validateReferralCodeFormat(String code) {
    // Basic format validation: non-empty, alphanumeric, reasonable length
    if (code.isEmpty) return false;
    if (code.length < 4 || code.length > 20) return false;
    // Allow alphanumeric and some special characters
    final regex = RegExp(r'^[A-Za-z0-9_-]+$');
    return regex.hasMatch(code);
  }

  /// Get referral user by code (gets info about the user who owns the referral code)
  /// Note: This may not be available in the API, returning null for now
  Future<UserModel?> getReferralUserByCode(String code) async {
    try {
      // The backend API doesn't have a direct endpoint to get user by referral code
      // We'll need to check if this functionality is needed
      // For now, return null as this might not be required
      log('⚠️ [ApiRepository] getReferralUserByCode not implemented - API may not support this');
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting referral user by code: $e');
      return null;
    }
  }

  /// Apply referral code (creates referral relationship)
  Future<bool> addReferral(ReferralModel referral) async {
    try {
      final response = await _api.post<Map<String, dynamic>>(
        '/mobile/referrals/apply',
        body: {
          'referral_code': referral.referralBy ??
              referral.referralCode, // The code being applied
        },
        requireAuth: true,
        parser: (data) => data as Map<String, dynamic>,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error adding referral: $e');
      return false;
    }
  }

  // ======================
  // BANNER APIs
  // ======================

  /// Get all banners
  Future<List<BannerModel>> getBanners() async {
    try {
      final response = await _api.get<List>(
        '/banners',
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
            .map((json) => BannerModel.fromJson(json as Map<String, dynamic>))
            .where((banner) =>
                banner.enable == true) // Only return enabled banners
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting banners: $e');
      return [];
    }
  }

  // ======================
  // PAYMENT METHODS APIs
  // ======================

  /// Get payment methods (saved payment methods like cards, UPI)
  Future<List<Map<String, dynamic>>> getPaymentMethods() async {
    try {
      final response = await _api.get<List>(
        '/mobile/payments/methods',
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
            .map((json) => json as Map<String, dynamic>)
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting payment methods: $e');
      return [];
    }
  }

  /// Get payment settings (payment gateway configuration)
  /// Returns PaymentModel with enabled payment gateways
  Future<PaymentModel?> getPaymentSettings() async {
    try {
      final response = await _api.get<Map<String, dynamic>>(
        '/mobile/settings/payment',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          return data as Map<String, dynamic>;
        },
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

  /// Upload profile image (file)
  Future<String?> uploadProfileImage(File imageFile) async {
    try {
      // Convert file to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      return await uploadImageBase64(
        base64Image: base64Image,
        folder: 'profiles',
      );
    } catch (e) {
      log('❌ [ApiRepository] Error uploading profile image: $e');
      return null;
    }
  }

  // ======================
  // INTERCITY APIs
  // ======================

  /// Get intercity services
  Future<List<dynamic>> getIntercityServices() async {
    try {
      final response = await _api.get<List>(
        '/services',
        queryParams: {'type': 'intercity'},
        requireAuth: false,
        parser: (data) {
          if (data is List) {
            return data;
          }
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        // Return raw data - let controller handle conversion
        return response.data as List;
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting intercity services: $e');
      return [];
    }
  }

  /// Get freight vehicles
  Future<List<dynamic>> getFreightVehicles() async {
    try {
      final response = await _api.get<List>(
        '/vehicle-types',
        queryParams: {'type': 'freight'},
        requireAuth: false,
        parser: (data) {
          if (data is List) {
            return data;
          }
          if (data is Map && data['data'] != null) {
            return data['data'] as List;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        // Return raw data - let controller handle conversion
        return response.data as List;
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting freight vehicles: $e');
      return [];
    }
  }

  // ======================
  // ADDITIONAL METHODS
  // ======================

  /// Update referral amount for an order
  Future<bool> updateReferralAmount(String orderId) async {
    try {
      final response = await _api.post(
        '/mobile/referrals/update-amount',
        body: {'order_id': orderId},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating referral amount: $e');
      return false;
    }
  }

  /// Update wallet balance (add or subtract amount)
  Future<bool> updateWalletBalance(double amount) async {
    try {
      final response = await _api.put(
        '/mobile/customer/wallet',
        body: {'amount': amount},
        requireAuth: true,
      );
      return response.success;
    } catch (e) {
      log('❌ [ApiRepository] Error updating wallet balance: $e');
      return false;
    }
  }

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

  /// Get order by ID (alias for getOrderById)
  Future<OrderModel?> getOrder(String orderId) async {
    return getOrderById(orderId);
  }

  /// Get intercity order by ID (alias for getIntercityOrderById)
  Future<InterCityOrderModel?> getInterCityOrder(String orderId) async {
    return getIntercityOrderById(orderId);
  }

  /// Get review by order ID
  Future<ReviewModel?> getReviewByOrderId(String orderId) async {
    try {
      final response = await _api.get<Map<String, dynamic>?>(
        '/mobile/orders/$orderId/review',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null) {
            return data['data'] as Map<String, dynamic>;
          }
          // Return null if no data
          return null;
        },
      );

      if (response.success && response.data != null) {
        return ReviewModel.fromJson(response.data!);
      }
      return null;
    } catch (e) {
      log('❌ [ApiRepository] Error getting review by order ID: $e');
      return null;
    }
  }

  /// Get wallet transactions
  Future<List<WalletTransactionModel>> getWalletTransactions() async {
    try {
      final response = await _api.get<List>(
        '/mobile/wallet/transactions',
        requireAuth: true,
        parser: (data) {
          if (data is Map && data['data'] != null && data['data']['transactions'] != null) {
            return data['data']['transactions'] as List;
          }
          if (data is List) {
            return data;
          }
          return [];
        },
      );

      if (response.success && response.data != null) {
        return response.data!
            .map((json) => WalletTransactionModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      log('❌ [ApiRepository] Error getting wallet transactions: $e');
      return [];
    }
  }
}
