import 'dart:developer';
import 'package:driver/constant/show_toast_dialog.dart';
import 'package:driver/model/review_model.dart';
import 'package:driver/services/api_service.dart';
import 'package:driver/services/auth_service.dart';
import 'package:get/get.dart';

class ReviewsController extends GetxController {
  final ApiService _apiService = ApiService.instance;

  RxList<ReviewModel> reviews = <ReviewModel>[].obs;
  RxBool isLoading = false.obs;
  RxString selectedFilter = 'all'.obs; // 'all', '5', '4', '3', '2', '1'
  
  // Statistics
  RxDouble averageRating = 0.0.obs;
  RxInt totalReviews = 0.obs;
  RxMap<int, int> ratingDistribution = <int, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadReviews();
  }

  /// Load driver reviews from API
  Future<void> loadReviews({String? driverId}) async {
    try {
      isLoading.value = true;
      
      // Get current driver ID from auth service or pass as parameter
      final currentDriverId = driverId ?? await ApiService.instance.getUserId();
      if (currentDriverId == null || currentDriverId.isEmpty) {
        log('❌ Driver ID is null or empty');
        isLoading.value = false;
        return;
      }
      
      final queryParams = <String, String>{
        'driver_id': currentDriverId,
        'review_type': 'driver',
        'sort_by': 'created_at',
        'sort_order': 'desc',
      };

      final response = await _apiService.get<List<ReviewModel>>(
        '/reviews',
        queryParams: queryParams,
        requireAuth: false, // Reviews are public
        parser: (data) {
          if (data is List) {
            return data.map((e) => ReviewModel.fromJson(e as Map<String, dynamic>)).toList();
          }
          return <ReviewModel>[];
        },
      );

      if (response.success && response.data != null) {
        reviews.value = response.data!;
        _calculateStatistics();
        _applyFilter();
      } else {
        ShowToastDialog.showToast(response.message ?? 'Failed to load reviews');
      }
    } catch (e) {
      log('Error loading reviews: $e');
      ShowToastDialog.showToast('Failed to load reviews');
    } finally {
      isLoading.value = false;
    }
  }

  /// Calculate statistics
  void _calculateStatistics() {
    if (reviews.isEmpty) {
      averageRating.value = 0.0;
      totalReviews.value = 0;
      ratingDistribution.value = {};
      return;
    }

    totalReviews.value = reviews.length;
    
    // Calculate average rating
    double sum = 0.0;
    final distribution = <int, int>{};
    
    for (var review in reviews) {
      final rating = double.tryParse(review.rating?.toString() ?? '0') ?? 0.0;
      sum += rating;
      
      final ratingInt = rating.round();
      distribution[ratingInt] = (distribution[ratingInt] ?? 0) + 1;
    }
    
    averageRating.value = sum / totalReviews.value;
    ratingDistribution.value = distribution;
  }

  /// Apply filter
  void _applyFilter() {
    // Filter is applied in the UI, not here
    // This method can be used for additional filtering logic if needed
  }

  /// Change filter
  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }

  /// Get filtered reviews
  List<ReviewModel> getFilteredReviews() {
    if (selectedFilter.value == 'all') {
      return reviews;
    }
    
    final filterRating = int.tryParse(selectedFilter.value);
    if (filterRating == null) {
      return reviews;
    }
    
    return reviews.where((review) {
      final rating = double.tryParse(review.rating?.toString() ?? '0') ?? 0.0;
      return rating.round() == filterRating;
    }).toList();
  }

  /// Get percentage for rating
  double getRatingPercentage(int rating) {
    if (totalReviews.value == 0) return 0.0;
    final count = ratingDistribution[rating] ?? 0;
    return (count / totalReviews.value) * 100;
  }
}

