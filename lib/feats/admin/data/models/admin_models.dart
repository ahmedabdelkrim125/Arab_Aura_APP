class AdminStats {
  const AdminStats({
    required this.totalUsers,
    required this.sellersCount,
    required this.driversCount,
    required this.collectorsCount,
    required this.customersCount,
    required this.totalProducts,
    required this.totalOrders,
    required this.activeOrders,
    required this.deliveredOrders,
    required this.totalHubs,
    required this.activeBrands,
    required this.totalRevenue,
    required this.platformCommission,
  });

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    int i(String key) => ((json[key] as num?) ?? 0).toInt();
    return AdminStats(
      totalUsers: i('totalUsers'),
      sellersCount: i('sellersCount'),
      driversCount: i('driversCount'),
      collectorsCount: i('collectorsCount'),
      customersCount: i('customersCount'),
      totalProducts: i('totalProducts'),
      totalOrders: i('totalOrders'),
      activeOrders: i('activeOrders'),
      deliveredOrders: i('deliveredOrders'),
      totalHubs: i('totalHubs'),
      activeBrands: i('activeBrands'),
      totalRevenue: (json['totalRevenue'] as num?) ?? 0,
      platformCommission: (json['platformCommission'] as num?) ?? 0,
    );
  }

  final int totalUsers;
  final int sellersCount;
  final int driversCount;
  final int collectorsCount;
  final int customersCount;
  final int totalProducts;
  final int totalOrders;
  final int activeOrders;
  final int deliveredOrders;
  final int totalHubs;
  final int activeBrands;
  final num totalRevenue;
  final num platformCommission;
}

class AdminBucket {
  const AdminBucket({
    required this.label,
    required this.count,
    required this.revenue,
  });

  final String label;
  final int count;
  final num revenue;
}

class AdminAnalytics {
  const AdminAnalytics({
    required this.ordersByStatus,
    required this.ordersByGovernorate,
    required this.topBrands,
    required this.aiTotalScans,
    required this.aiAvgConfidencePercent,
    required this.aiAvgInferenceTimeMs,
  });

  factory AdminAnalytics.fromJson(Map<String, dynamic> json) {
    List<AdminBucket> buckets(String key, String labelKey, String countKey) {
      final raw = json[key];
      if (raw is! List) return const <AdminBucket>[];
      return raw.whereType<Map<String, dynamic>>().map((e) {
        return AdminBucket(
          label: (e[labelKey] ?? '').toString(),
          count: ((e[countKey] as num?) ?? 0).toInt(),
          revenue: (e['revenue'] as num?) ?? 0,
        );
      }).toList();
    }

    final ai = json['aiTelemetry'] as Map<String, dynamic>? ?? const {};
    return AdminAnalytics(
      ordersByStatus: buckets('ordersByStatus', 'status', 'count'),
      ordersByGovernorate: buckets(
        'ordersByGovernorate',
        'governorate',
        'ordersCount',
      ),
      topBrands: buckets('topBrands', 'brandName', 'unitsSold'),
      aiTotalScans: ((ai['totalScans'] as num?) ?? 0).toInt(),
      aiAvgConfidencePercent: (ai['avgConfidencePercent'] as num?) ?? 0,
      aiAvgInferenceTimeMs: (ai['avgInferenceTimeMs'] as num?) ?? 0,
    );
  }

  final List<AdminBucket> ordersByStatus;
  final List<AdminBucket> ordersByGovernorate;
  final List<AdminBucket> topBrands;
  final int aiTotalScans;
  final num aiAvgConfidencePercent;
  final num aiAvgInferenceTimeMs;
}

class AdminBrand {
  const AdminBrand({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.brandType,
    required this.status,
    required this.sellerName,
    required this.sellerEmail,
  });

  factory AdminBrand.fromJson(Map<String, dynamic> json) {
    final seller = json['seller'];
    final sellerMap = seller is Map<String, dynamic> ? seller : const {};
    return AdminBrand(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? json['storeName'] ?? '').toString(),
      nameAr: (json['nameAr'] ?? json['storeName'] ?? json['name'] ?? '')
          .toString(),
      brandType: (json['brandType'] ?? json['contractType'] ?? '').toString(),
      status: (json['status'] ?? 'pending').toString(),
      sellerName: (sellerMap['name'] ?? '').toString(),
      sellerEmail: (sellerMap['email'] ?? '').toString(),
    );
  }

  final String id;
  final String name;
  final String nameAr;
  final String brandType;
  final String status;
  final String sellerName;
  final String sellerEmail;

  String label(bool isArabic) => isArabic && nameAr.isNotEmpty ? nameAr : name;
}
