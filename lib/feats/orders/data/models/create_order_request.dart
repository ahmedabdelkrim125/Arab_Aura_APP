import 'shipping_address.dart';
import 'shipping_type.dart';

class OrderItemRequest {
  const OrderItemRequest({
    required this.productId,
    required this.productTitle,
    required this.brandName,
    required this.unitPrice,
    required this.quantity,
    required this.size,
    required this.color,
  });

  final String productId;
  final String productTitle;
  final String? brandName;
  final num unitPrice;
  final int quantity;
  final String size;
  final String color;

  Map<String, dynamic> toJson() => {
    // Not in the Postman example, but harmless if the backend ignores it and
    // needed if it ever links order items to catalog products.
    if (productId.isNotEmpty) 'productId': productId,
    'productTitle': productTitle,
    if (brandName != null) 'brandName': brandName,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'size': size,
    'color': color,
  };
}

/// Body of `POST /orders` (see the "Create Order" request in the collection).
class CreateOrderRequest {
  const CreateOrderRequest({
    required this.shippingType,
    required this.paymentMethod,
    required this.shippingAddress,
    required this.items,
  });

  final ShippingType shippingType;
  final PaymentMethod paymentMethod;
  final ShippingAddress shippingAddress;
  final List<OrderItemRequest> items;

  Map<String, dynamic> toJson() => {
    'shippingType': shippingType.apiValue,
    'paymentMethod': paymentMethod.apiValue,
    'shippingAddress': shippingAddress.toJson(),
    if (shippingAddress.lat != null && shippingAddress.lng != null) ...{
      'deliveryLat': shippingAddress.lat,
      'deliveryLng': shippingAddress.lng,
    },
    'items': items.map((item) => item.toJson()).toList(),
  };
}
