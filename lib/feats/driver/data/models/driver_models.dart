class DriverMetrics {
  const DriverMetrics({
    required this.earnedDeliveryFees,
    required this.successRate,
    required this.rating,
    required this.assignedCount,
    required this.deliveredCount,
  });

  factory DriverMetrics.fromJson(Map<String, dynamic> json) {
    return DriverMetrics(
      earnedDeliveryFees: (json['earnedDeliveryFees'] as num?) ?? 0,
      successRate: (json['successRate'] ?? '0%').toString(),
      rating: (json['rating'] ?? '5.0').toString(),
      assignedCount:
          ((json['assignedCount'] ??
                      json['totalAssigned'] ??
                      json['activeDeliveries'] ??
                      0)
                  as num)
              .toInt(),
      deliveredCount:
          ((json['deliveredCount'] ??
                      json['completedDeliveries'] ??
                      json['totalDelivered'] ??
                      0)
                  as num)
              .toInt(),
    );
  }

  final num earnedDeliveryFees;
  final String successRate;
  final String rating;
  final int assignedCount;
  final int deliveredCount;
}
