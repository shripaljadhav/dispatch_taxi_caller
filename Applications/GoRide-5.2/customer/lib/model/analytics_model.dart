/// Customer Analytics model matching backend API response
class CustomerAnalyticsModel {
  final AnalyticsSummary? summary;
  final List<MonthlySpending>? monthlyTrend;
  final FavoriteService? favoriteService;
  final double? lifetimeValue;
  final List<ServiceUsage>? serviceUsage;
  final List<PaymentBreakdown>? paymentBreakdown;
  final List<Map<String, dynamic>>? frequentRoutes;
  final String? startDate;
  final String? endDate;

  CustomerAnalyticsModel({
    this.summary,
    this.monthlyTrend,
    this.favoriteService,
    this.lifetimeValue,
    this.serviceUsage,
    this.paymentBreakdown,
    this.frequentRoutes,
    this.startDate,
    this.endDate,
  });

  factory CustomerAnalyticsModel.fromJson(Map<String, dynamic> json) {
    // Handle nested summary structure
    final summaryData = json['summary'] ?? json;
    
    return CustomerAnalyticsModel(
      summary: summaryData is Map
          ? AnalyticsSummary.fromJson(summaryData as Map<String, dynamic>)
          : null,
      monthlyTrend: json['monthly_spending'] != null || json['monthly_trend'] != null
          ? ((json['monthly_spending'] ?? json['monthly_trend']) as List)
              .map((e) => MonthlySpending.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      favoriteService: (summaryData is Map && summaryData['favorite_service'] != null)
          ? FavoriteService.fromJson(summaryData['favorite_service'] as Map<String, dynamic>)
          : null,
      lifetimeValue: (summaryData is Map ? summaryData['lifetime_value'] : json['lifetime_value']) != null
          ? ((summaryData is Map ? summaryData['lifetime_value'] : json['lifetime_value']) as num?)?.toDouble()
          : null,
      serviceUsage: json['service_usage'] != null
          ? (json['service_usage'] as List)
              .map((e) => ServiceUsage.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      paymentBreakdown: json['payment_breakdown'] != null
          ? (json['payment_breakdown'] as List)
              .map((e) => PaymentBreakdown.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      frequentRoutes: json['frequent_routes'] != null
          ? (json['frequent_routes'] as List)
              .map((e) => e as Map<String, dynamic>)
              .toList()
          : null,
      startDate: json['start_date'] ?? json['period']?['start_date'],
      endDate: json['end_date'] ?? json['period']?['end_date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary?.toJson(),
      'monthly_trend': monthlyTrend?.map((e) => e.toJson()).toList(),
      'favorite_service': favoriteService?.toJson(),
      'lifetime_value': lifetimeValue,
      'service_usage': serviceUsage?.map((e) => e.toJson()).toList(),
      'payment_breakdown': paymentBreakdown?.map((e) => e.toJson()).toList(),
      'frequent_routes': frequentRoutes,
      'start_date': startDate,
      'end_date': endDate,
    };
  }
}

class FavoriteService {
  final String? id;
  final String? name;

  FavoriteService({this.id, this.name});

  factory FavoriteService.fromJson(Map<String, dynamic> json) {
    return FavoriteService(
      id: json['id']?.toString(),
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class ServiceUsage {
  final String? serviceId;
  final String? serviceName;
  final int rides;
  final double totalSpent;

  ServiceUsage({
    this.serviceId,
    this.serviceName,
    required this.rides,
    required this.totalSpent,
  });

  factory ServiceUsage.fromJson(Map<String, dynamic> json) {
    return ServiceUsage(
      serviceId: json['service_id']?.toString(),
      serviceName: json['service_name'],
      rides: json['rides'] ?? 0,
      totalSpent: (json['total_spent'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_id': serviceId,
      'service_name': serviceName,
      'rides': rides,
      'total_spent': totalSpent,
    };
  }
}

class PaymentBreakdown {
  final String? paymentType;
  final int rides;
  final double totalSpent;

  PaymentBreakdown({
    this.paymentType,
    required this.rides,
    required this.totalSpent,
  });

  factory PaymentBreakdown.fromJson(Map<String, dynamic> json) {
    return PaymentBreakdown(
      paymentType: json['payment_type'],
      rides: json['rides'] ?? 0,
      totalSpent: (json['total_spent'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'payment_type': paymentType,
      'rides': rides,
      'total_spent': totalSpent,
    };
  }
}

class AnalyticsSummary {
  final int totalRides;
  final int completedRides;
  final int cancelledRides;
  final double totalSpent;
  final double averageFare;
  final double? lifetimeValue;

  AnalyticsSummary({
    required this.totalRides,
    required this.completedRides,
    required this.cancelledRides,
    required this.totalSpent,
    required this.averageFare,
    this.lifetimeValue,
  });

  factory AnalyticsSummary.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummary(
      totalRides: json['total_rides'] ?? 0,
      completedRides: json['completed_rides'] ?? 0,
      cancelledRides: json['cancelled_rides'] ?? 0,
      totalSpent: (json['total_spent'] ?? 0.0).toDouble(),
      averageFare: (json['average_fare'] ?? 0.0).toDouble(),
      lifetimeValue: (json['lifetime_value'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_rides': totalRides,
      'completed_rides': completedRides,
      'cancelled_rides': cancelledRides,
      'total_spent': totalSpent,
      'average_fare': averageFare,
      'lifetime_value': lifetimeValue,
    };
  }
}

class MonthlySpending {
  final String month;
  final double spending;
  final int rides;

  MonthlySpending({
    required this.month,
    required this.spending,
    required this.rides,
  });

  factory MonthlySpending.fromJson(Map<String, dynamic> json) {
    return MonthlySpending(
      month: json['month'] ?? '',
      spending: (json['spending'] ?? json['amount'] ?? 0.0).toDouble(),
      rides: json['rides'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'month': month,
      'spending': spending,
      'rides': rides,
    };
  }
}

