import '../../../products/data/models/product_model.dart';
import '../../../products/data/models/product_options.dart';

class CartItem {
  const CartItem({
    required this.productId,
    required this.titleAr,
    required this.titleEn,
    required this.brandName,
    required this.imageUrl,
    required this.price,
    required this.stock,
    required this.size,
    required this.color,
    required this.quantity,
  });

  factory CartItem.fromProduct(
    ProductModel product, {
    required String size,
    required String color,
    required int quantity,
  }) {
    return CartItem(
      productId: product.id,
      titleAr: product.titleAr,
      titleEn: product.titleEn,
      brandName: product.brandName,
      imageUrl: product.imageUrl,
      price: product.price,
      stock: product.stock,
      size: size,
      color: color,
      quantity: quantity,
    );
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: (json['productId'] as String?) ?? '',
      titleAr: json['titleAr'] as String?,
      titleEn: json['titleEn'] as String?,
      brandName: json['brandName'] as String?,
      imageUrl: json['imageUrl'] as String?,
      price: (json['price'] as num?) ?? 0,
      stock: (json['stock'] as num?)?.toInt(),
      size: (json['size'] as String?) ?? '',
      color: (json['color'] as String?) ?? '',
      quantity: ((json['quantity'] as num?)?.toInt() ?? 1)
          .clamp(1, 999)
          .toInt(),
    );
  }

  final String productId;
  final String? titleAr;
  final String? titleEn;
  final String? brandName;
  final String? imageUrl;
  final num price;
  final int? stock;
  final String size;
  final String color;
  final int quantity;

  String get key => '$productId|$size|$color';

  num get lineTotal => price * quantity;

  int get maxQuantity {
    final available = stock;
    if (available == null) return ProductOptions.maxQuantity;
    if (available < 1) return 1;
    return available < ProductOptions.maxQuantity
        ? available
        : ProductOptions.maxQuantity;
  }

  String title(bool isArabic) {
    final preferred = isArabic ? titleAr : titleEn;
    final fallback = isArabic ? titleEn : titleAr;
    return preferred ?? fallback ?? '';
  }

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      titleAr: titleAr,
      titleEn: titleEn,
      brandName: brandName,
      imageUrl: imageUrl,
      price: price,
      stock: stock,
      size: size,
      color: color,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'titleAr': titleAr,
    'titleEn': titleEn,
    'brandName': brandName,
    'imageUrl': imageUrl,
    'price': price,
    'stock': stock,
    'size': size,
    'color': color,
    'quantity': quantity,
  };
}
