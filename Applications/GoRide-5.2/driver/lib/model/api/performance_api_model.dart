/// Performance metrics model matching backend API response
class PerformanceApiModel {
  final PerformanceMetrics metrics;
  final PerformanceComparison? comparison;
  final Map<String, dynamic>? trends;
  final List<Map<String, dynamic>>? badges;

  PerformanceApiModel({
    required this.metrics,
    this.comparison,
    this.trends,
    this.badges,
  });

  factory PerformanceApiModel.fromJson(Map<String, dynamic> json) {
    return PerformanceApiModel(
      metrics: PerformanceMetrics.fromJson(json['metrics'] ?? {}),
      comparison: json['comparison'] != null
          ? PerformanceComparison.fromJson(json['comparison'] as Map<String, dynamic>)
          : null,
      trends: json['trends'] as Map<String, dynamic>?,
      badges: json['badges'] != null
          ? (json['badges'] as List).map((e) => e as Map<String, dynamic>).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'metrics': metrics.toJson(),
      'comparison': comparison?.toJson(),
      'trends': trends,
      'badges': badges,
    };
  }
}

class PerformanceMetrics {
  final int totalRides;
  final int completedRides;
  final int cancelledRides;
  final double? averageRating;
  final int totalRatings;
  final double completionRate;
  final double cancellationRate;
  final double? acceptanceRate;
  final double? onTimeRate;
  final double totalEarnings;
  final double driverEarnings;
  final double averageEarningsPerRide;

  PerformanceMetrics({
    required this.totalRides,
    required this.completedRides,
    required this.cancelledRides,
    this.averageRating,
    required this.totalRatings,
    required this.completionRate,
    required this.cancellationRate,
    this.acceptanceRate,
    this.onTimeRate,
    required this.totalEarnings,
    required this.driverEarnings,
    required this.averageEarningsPerRide,
  });

  factory PerformanceMetrics.fromJson(Map<String, dynamic> json) {
    return PerformanceMetrics(
      totalRides: json['total_rides'] ?? 0,
      completedRides: json['completed_rides'] ?? 0,
      cancelledRides: json['cancelled_rides'] ?? 0,
      averageRating: json['average_rating']?.toDouble(),
      totalRatings: json['total_ratings'] ?? 0,
      completionRate: (json['completion_rate'] ?? 0.0).toDouble(),
      cancellationRate: (json['cancellation_rate'] ?? 0.0).toDouble(),
      acceptanceRate: json['acceptance_rate']?.toDouble(),
      onTimeRate: json['on_time_rate']?.toDouble(),
      totalEarnings: (json['total_earnings'] ?? 0.0).toDouble(),
      driverEarnings: (json['driver_earnings'] ?? 0.0).toDouble(),
      averageEarningsPerRide: (json['average_earnings_per_ride'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_rides': totalRides,
      'completed_rides': completedRides,
      'cancelled_rides': cancelledRides,
      'average_rating': averageRating,
      'total_ratings': totalRatings,
      'completion_rate': completionRate,
      'cancellation_rate': cancellationRate,
      'acceptance_rate': acceptanceRate,
      'on_time_rate': onTimeRate,
      'total_earnings': totalEarnings,
      'driver_earnings': driverEarnings,
      'average_earnings_per_ride': averageEarningsPerRide,
    };
  }
}

class PerformanceComparison {
  final ComparisonData rides;
  final ComparisonData earnings;

  PerformanceComparison({
    required this.rides,
    required this.earnings,
  });

  factory PerformanceComparison.fromJson(Map<String, dynamic> json) {
    return PerformanceComparison(
      rides: ComparisonData.fromJson(json['rides'] ?? {}),
      earnings: ComparisonData.fromJson(json['earnings'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rides': rides.toJson(),
      'earnings': earnings.toJson(),
    };
  }
}

class ComparisonData {
  final int current;
  final int previous;
  final double change;
  final String trend; // 'up' or 'down'

  ComparisonData({
    required this.current,
    required this.previous,
    required this.change,
    required this.trend,
  });

  factory ComparisonData.fromJson(Map<String, dynamic> json) {
    return ComparisonData(
      current: json['current'] ?? 0,
      previous: json['previous'] ?? 0,
      change: (json['change'] ?? 0.0).toDouble(),
      trend: json['trend'] ?? 'neutral',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current': current,
      'previous': previous,
      'change': change,
      'trend': trend,
    };
  }
}

