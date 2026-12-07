import 'package:latlong2/latlong.dart';

import '../../../map/data/geo_parse.dart';

class MicroHub {
  const MicroHub({
    required this.id,
    required this.code,
    required this.name,
    required this.nameAr,
    required this.governorate,
    required this.city,
    required this.address,
    required this.active,
    this.location,
  });

  factory MicroHub.fromJson(Map<String, dynamic> json) {
    return MicroHub(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      code: (json['code'] ?? json['hubCode'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      nameAr: (json['nameAr'] ?? json['name'] ?? '').toString(),
      governorate: (json['governorate'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      active: json['active'] != false,
      location: GeoParse.fromJson(json),
    );
  }

  final String id;
  final String code;
  final String name;
  final String nameAr;
  final String governorate;
  final String city;
  final String address;
  final bool active;

  /// Hub coordinates when the API sends them; maps otherwise place the hub at
  /// its city centre.
  final LatLng? location;

  String label(bool isArabic) => isArabic && nameAr.isNotEmpty ? nameAr : name;
}

class HubMetrics {
  const HubMetrics({
    required this.totalHandled,
    required this.pendingCollection,
    required this.receivedInHub,
    required this.dispatchedToDrivers,
    required this.completedDelivered,
    required this.consolidationSavings,
    required this.hubCapacityUsed,
  });

  factory HubMetrics.fromJson(Map<String, dynamic> json) {
    return HubMetrics(
      totalHandled: ((json['totalHandled'] as num?) ?? 0).toInt(),
      pendingCollection: ((json['pendingCollection'] as num?) ?? 0).toInt(),
      receivedInHub: ((json['receivedInHub'] as num?) ?? 0).toInt(),
      dispatchedToDrivers: ((json['dispatchedToDrivers'] as num?) ?? 0).toInt(),
      completedDelivered: ((json['completedDelivered'] as num?) ?? 0).toInt(),
      consolidationSavings: (json['consolidationSavings'] ?? '').toString(),
      hubCapacityUsed: (json['hubCapacityUsed'] ?? '0%').toString(),
    );
  }

  final int totalHandled;
  final int pendingCollection;
  final int receivedInHub;
  final int dispatchedToDrivers;
  final int completedDelivered;
  final String consolidationSavings;
  final String hubCapacityUsed;
}

class HubPackage {
  const HubPackage({
    required this.packageId,
    required this.status,
    required this.driverName,
    required this.ordersCount,
    this.destinationArea = '',
    this.totalRevenue = 0,
  });

  factory HubPackage.fromJson(Map<String, dynamic> json) {
    final orders = json['orders'];
    var driver = (json['driverName'] ?? '').toString().trim();
    if (driver.isEmpty && orders is List) {
      for (final item in orders) {
        if (item is Map<String, dynamic>) {
          final dn = (item['driverName'] ?? '').toString().trim();
          if (dn.isNotEmpty) {
            driver = dn;
            break;
          }
        }
      }
    }
    return HubPackage(
      packageId: (json['packageId'] ?? json['_id'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      driverName: driver,
      ordersCount: orders is List
          ? orders.length
          : ((json['ordersCount'] as num?) ?? 0).toInt(),
      destinationArea: (json['destinationArea'] ?? '').toString(),
      totalRevenue: (json['totalRevenue'] as num?) ?? 0,
    );
  }

  final String packageId;
  final String status;
  final String driverName;
  final int ordersCount;
  final String destinationArea;
  final num totalRevenue;
}
