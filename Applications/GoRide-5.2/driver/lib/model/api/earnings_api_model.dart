/// Earnings model matching backend API response
class EarningsApiModel {
  final String period;
  final String? startDate;
  final String? endDate;
  final EarningsSummary summary;
  final EarningsBreakdown breakdown;
  final PendingEarnings pending;
  final PayoutInfo payoutInfo;

  EarningsApiModel({
    required this.period,
    this.startDate,
    this.endDate,
    required this.summary,
    required this.breakdown,
    required this.pending,
    required this.payoutInfo,
  });

  factory EarningsApiModel.fromJson(Map<String, dynamic> json) {
    return EarningsApiModel(
      period: json['period'] ?? 'month',
      startDate: json['start_date']?.toString(),
      endDate: json['end_date']?.toString(),
      summary: EarningsSummary.fromJson(json['summary'] ?? {}),
      breakdown: EarningsBreakdown.fromJson(json['breakdown'] ?? {}),
      pending: PendingEarnings.fromJson(json['pending'] ?? {}),
      payoutInfo: PayoutInfo.fromJson(json['payout_info'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period,
      'start_date': startDate,
      'end_date': endDate,
      'summary': summary.toJson(),
      'breakdown': breakdown.toJson(),
      'pending': pending.toJson(),
      'payout_info': payoutInfo.toJson(),
    };
  }
}

class EarningsSummary {
  final double totalEarnings;
  final double totalCommission;
  final double driverEarnings;
  final double tips;
  final double bonuses;
  final double deductions;
  final double netEarnings;
  final int totalOrders;
  final double totalHours;

  EarningsSummary({
    required this.totalEarnings,
    required this.totalCommission,
    required this.driverEarnings,
    required this.tips,
    required this.bonuses,
    required this.deductions,
    required this.netEarnings,
    this.totalOrders = 0,
    this.totalHours = 0.0,
  });

  factory EarningsSummary.fromJson(Map<String, dynamic> json) {
    return EarningsSummary(
      totalEarnings: (json['total_earnings'] ?? 0.0).toDouble(),
      totalCommission: (json['total_commission'] ?? 0.0).toDouble(),
      driverEarnings: (json['driver_earnings'] ?? 0.0).toDouble(),
      tips: (json['tips'] ?? 0.0).toDouble(),
      bonuses: (json['bonuses'] ?? 0.0).toDouble(),
      deductions: (json['deductions'] ?? 0.0).toDouble(),
      netEarnings: (json['net_earnings'] ?? 0.0).toDouble(),
      totalOrders: json['total_orders'] ?? 0,
      totalHours: (json['total_hours'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_earnings': totalEarnings,
      'total_commission': totalCommission,
      'driver_earnings': driverEarnings,
      'tips': tips,
      'bonuses': bonuses,
      'deductions': deductions,
      'net_earnings': netEarnings,
      'total_orders': totalOrders,
      'total_hours': totalHours,
    };
  }
}

class EarningsBreakdown {
  final List<ServiceEarnings> byService;
  final List<DailyEarnings> dailyTrend;

  EarningsBreakdown({
    required this.byService,
    required this.dailyTrend,
  });

  factory EarningsBreakdown.fromJson(Map<String, dynamic> json) {
    return EarningsBreakdown(
      byService: (json['by_service'] as List<dynamic>?)
          ?.map((v) => ServiceEarnings.fromJson(v as Map<String, dynamic>))
          .toList() ?? [],
      dailyTrend: (json['daily_trend'] as List<dynamic>?)
          ?.map((v) => DailyEarnings.fromJson(v as Map<String, dynamic>))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'by_service': byService.map((v) => v.toJson()).toList(),
      'daily_trend': dailyTrend.map((v) => v.toJson()).toList(),
    };
  }
}

class ServiceEarnings {
  final String? serviceName;
  final double total;
  final double commission;
  final double driverEarnings;
  final int rides;

  ServiceEarnings({
    this.serviceName,
    required this.total,
    required this.commission,
    required this.driverEarnings,
    required this.rides,
  });

  factory ServiceEarnings.fromJson(Map<String, dynamic> json) {
    return ServiceEarnings(
      serviceName: json['service_name'],
      total: (json['total'] ?? 0.0).toDouble(),
      commission: (json['commission'] ?? 0.0).toDouble(),
      driverEarnings: (json['driver_earnings'] ?? 0.0).toDouble(),
      rides: json['rides'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'service_name': serviceName,
      'total': total,
      'commission': commission,
      'driver_earnings': driverEarnings,
      'rides': rides,
    };
  }
}

class DailyEarnings {
  final String date;
  final double total;
  final double commission;
  final double driverEarnings;
  final int rides;

  DailyEarnings({
    required this.date,
    required this.total,
    required this.commission,
    required this.driverEarnings,
    required this.rides,
  });

  factory DailyEarnings.fromJson(Map<String, dynamic> json) {
    return DailyEarnings(
      date: json['date'] ?? '',
      total: (json['total'] ?? 0.0).toDouble(),
      commission: (json['commission'] ?? 0.0).toDouble(),
      driverEarnings: (json['driver_earnings'] ?? 0.0).toDouble(),
      rides: json['rides'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date,
      'total': total,
      'commission': commission,
      'driver_earnings': driverEarnings,
      'rides': rides,
    };
  }
}

class PendingEarnings {
  final double pendingPayout;
  final int pendingOrders;

  PendingEarnings({
    required this.pendingPayout,
    required this.pendingOrders,
  });

  factory PendingEarnings.fromJson(Map<String, dynamic> json) {
    return PendingEarnings(
      pendingPayout: (json['pending_payout'] ?? 0.0).toDouble(),
      pendingOrders: json['pending_orders'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pending_payout': pendingPayout,
      'pending_orders': pendingOrders,
    };
  }
}

class PayoutInfo {
  final String? nextPayoutDate;
  final double currentWalletBalance;

  PayoutInfo({
    this.nextPayoutDate,
    required this.currentWalletBalance,
  });

  factory PayoutInfo.fromJson(Map<String, dynamic> json) {
    return PayoutInfo(
      nextPayoutDate: json['next_payout_date']?.toString(),
      currentWalletBalance: (json['current_wallet_balance'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'next_payout_date': nextPayoutDate,
      'current_wallet_balance': currentWalletBalance,
    };
  }
}









