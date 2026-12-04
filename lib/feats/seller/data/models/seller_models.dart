class SellerDailyPoint {
  const SellerDailyPoint({
    required this.day,
    required this.sales,
    required this.ordersCount,
    required this.heightPercent,
  });

  factory SellerDailyPoint.fromJson(Map<String, dynamic> json) {
    return SellerDailyPoint(
      day: (json['day'] ?? '').toString(),
      sales: (json['sales'] as num?) ?? 0,
      ordersCount: ((json['ordersCount'] as num?) ?? 0).toInt(),
      heightPercent: ((json['heightPercent'] as num?) ?? 15).toDouble(),
    );
  }

  final String day;
  final num sales;
  final int ordersCount;
  final double heightPercent;
}

class SellerMetrics {
  const SellerMetrics({
    required this.brandName,
    required this.grossSales,
    required this.netSales,
    required this.ordersCount,
    required this.unitsSold,
    required this.conversionRate,
    required this.pendingOrders,
    required this.readyForCollection,
    required this.outForDelivery,
    required this.dailyAnalytics,
  });

  factory SellerMetrics.fromJson(Map<String, dynamic> json) {
    final rawDaily = json['dailyAnalytics'];
    final daily = rawDaily is List
        ? rawDaily
              .whereType<Map<String, dynamic>>()
              .map(SellerDailyPoint.fromJson)
              .toList()
        : const <SellerDailyPoint>[];

    return SellerMetrics(
      brandName: (json['brandName'] ?? '').toString(),
      grossSales: (json['grossSales'] ?? json['totalSales'] ?? 0) as num,
      netSales: (json['netSales'] as num?) ?? 0,
      ordersCount: ((json['ordersCount'] as num?) ?? 0).toInt(),
      unitsSold: ((json['unitsSold'] as num?) ?? 0).toInt(),
      conversionRate: (json['conversionRate'] ?? '0%').toString(),
      pendingOrders: ((json['pendingOrders'] as num?) ?? 0).toInt(),
      readyForCollection: ((json['readyForCollection'] as num?) ?? 0).toInt(),
      outForDelivery: ((json['outForDelivery'] as num?) ?? 0).toInt(),
      dailyAnalytics: daily,
    );
  }

  final String brandName;
  final num grossSales;
  final num netSales;
  final int ordersCount;
  final int unitsSold;
  final String conversionRate;
  final int pendingOrders;
  final int readyForCollection;
  final int outForDelivery;
  final List<SellerDailyPoint> dailyAnalytics;
}
