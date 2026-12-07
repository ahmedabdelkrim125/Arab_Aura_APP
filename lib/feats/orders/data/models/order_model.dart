import 'package:latlong2/latlong.dart';

import '../../../map/data/geo_parse.dart';

class OrderLineItem {
  const OrderLineItem({
    required this.productId,
    required this.productTitle,
    required this.brandName,
    required this.unitPrice,
    required this.quantity,
    required this.size,
    required this.color,
    this.imageUrl,
  });

  factory OrderLineItem.fromJson(Map<String, dynamic> json) {
    return OrderLineItem(
      productId: (json['product'] ?? json['productId'] ?? '').toString(),
      productTitle:
          (json['productTitle'] ?? json['titleAr'] ?? json['title'] ?? '')
              .toString(),
      brandName: json['brandName']?.toString(),
      unitPrice: (json['unitPrice'] ?? json['price'] ?? 0) as num,
      quantity: ((json['quantity'] ?? 1) as num).toInt(),
      size: (json['size'] ?? '').toString(),
      color: (json['color'] ?? '').toString(),
      imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString(),
    );
  }

  final String productId;
  final String productTitle;
  final String? brandName;
  final num unitPrice;
  final int quantity;
  final String size;
  final String color;
  final String? imageUrl;
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerPhone,
    this.customerEmail,
    required this.governorate,
    required this.city,
    required this.address,
    required this.shippingType,
    required this.shippingFee,
    required this.itemsTotal,
    required this.totalAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.otpCode,
    required this.packageId,
    required this.hubName,
    required this.hubCode,
    required this.driverName,
    required this.driverPhone,
    required this.driverVehicle,
    required this.driverPlate,
    required this.items,
    required this.createdAt,
    this.updatedAt,
    this.driverId,
    this.hubAddress,
    this.hubCity,
    this.hubLocation,
    this.driverLocation,
    this.destinationLocation,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final hub = json['hub'] is Map<String, dynamic>
        ? json['hub'] as Map<String, dynamic>
        : null;
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(OrderLineItem.fromJson)
              .toList()
        : const <OrderLineItem>[];

    final addr = json['shippingAddress'] is Map<String, dynamic>
        ? json['shippingAddress'] as Map<String, dynamic>
        : null;

    final driver = json['driver'] is Map<String, dynamic>
        ? json['driver'] as Map<String, dynamic>
        : null;
    final driverId = driver != null
        ? (driver['_id'] ?? driver['id'])?.toString()
        : (json['driver'] is String ? json['driver'] as String : null);

    return OrderModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      orderNumber: (json['orderNumber'] ?? json['_id'] ?? '').toString(),
      customerName: (json['customerName'] ?? addr?['fullName'] ?? '')
          .toString(),
      customerPhone: (json['customerPhone'] ?? addr?['phone'] ?? '').toString(),
      customerEmail: (json['customerEmail'] ?? addr?['email'])?.toString(),
      governorate: (json['governorate'] ?? addr?['governorate'] ?? '')
          .toString(),
      city: (json['city'] ?? addr?['city'] ?? '').toString(),
      address: (json['address'] ?? addr?['address'] ?? '').toString(),
      shippingType: (json['shippingType'] ?? 'standard').toString(),
      shippingFee: (json['shippingFee'] as num?) ?? 0,
      itemsTotal: (json['itemsTotal'] as num?) ?? 0,
      totalAmount: (json['totalAmount'] ?? json['total'] ?? 0) as num,
      paymentMethod: (json['paymentMethod'] ?? 'cod').toString(),
      paymentStatus: (json['paymentStatus'] ?? 'unpaid').toString(),
      status: (json['status'] ?? 'pending').toString(),
      otpCode: json['otpCode']?.toString(),
      packageId: json['packageId']?.toString(),
      hubName: (hub?['nameAr'] ?? hub?['name'])?.toString(),
      hubCode: hub?['code']?.toString(),
      hubAddress: hub?['address']?.toString(),
      hubCity: hub?['city']?.toString(),
      hubLocation: hub == null
          ? null
          : GeoParse.fromJson(
              hub,
              keys: const ['location', 'coordinates', 'coords'],
            ),
      driverId: driverId,
      driverName: (json['driverName'] ?? driver?['name'])?.toString(),
      driverPhone: (json['driverPhone'] ?? driver?['phone'])?.toString(),
      driverVehicle: json['driverVehicle']?.toString(),
      driverPlate: json['driverPlate']?.toString(),
      items: parsedItems,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? '').toString()),
      driverLocation:
          GeoParse.fromJson(
            json,
            direct: false,
            keys: const [
              'driverLocation',
              'driverCurrentLocation',
              'currentLocation',
            ],
          ) ??
          GeoParse.fromJson(
            json,
            direct: true,
            keys: const ['driverLocation'],
          ) ??
          (driver == null
              ? null
              : GeoParse.fromJson(
                  driver,
                  keys: const ['location', 'currentLocation', 'coordinates'],
                )),
      destinationLocation:
          GeoParse.fromJson(
            addr ?? const <String, dynamic>{},
            keys: const ['location', 'coordinates', 'coords'],
          ) ??
          GeoParse.fromJson(
            json,
            direct: true,
            keys: const ['deliveryLocation', 'destinationLocation'],
          ),
    );
  }

  final String id;
  final String orderNumber;
  final String customerName;
  final String customerPhone;
  final String? customerEmail;
  final String governorate;
  final String city;
  final String address;
  final String shippingType;
  final num shippingFee;
  final num itemsTotal;
  final num totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String status;
  final String? otpCode;
  final String? packageId;
  final String? hubName;
  final String? hubCode;
  final String? hubAddress;
  final String? hubCity;
  final LatLng? hubLocation;
  final String? driverId;
  final String? driverName;
  final String? driverPhone;
  final String? driverVehicle;
  final String? driverPlate;
  final List<OrderLineItem> items;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Live driver position, when the API provides it.
  final LatLng? driverLocation;

  /// Exact drop-off coordinates, when the API provides them. Maps fall back to
  /// an approximate city-centre position otherwise.
  final LatLng? destinationLocation;

  String get lookupId => orderNumber.isNotEmpty ? orderNumber : id;

  static const List<String> pipeline = [
    'pending',
    'processing',
    'ready_for_collection',
    'collected_in_hub',
    'out_for_delivery',
    'delivered',
  ];

  static String localizedStatus(String status, bool isArabic) {
    return switch (status) {
      'pending' => isArabic ? 'قيد الانتظار' : 'Pending',
      'processing' => isArabic ? 'جاري التجهيز' : 'Processing',
      'ready_for_collection' =>
        isArabic ? 'جاهز للتجميع بالهب' : 'Ready for Hub',
      'collected_in_hub' => isArabic ? 'داخل مركز التجميع' : 'In Micro-Hub',
      'out_for_delivery' => isArabic ? 'خارج للتوصيل' : 'Out for Delivery',
      'delivered' => isArabic ? 'تم التسليم' : 'Delivered',
      'returned' => isArabic ? 'مرتجع' : 'Returned',
      _ => status,
    };
  }
}
