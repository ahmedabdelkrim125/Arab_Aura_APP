import 'product_model.dart';

class ProductResponse {
  const ProductResponse({required this.product});

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final source = data is Map<String, dynamic> ? data : json;
    final nested = source['product'];
    final map = nested is Map<String, dynamic> ? nested : source;
    return ProductResponse(product: ProductModel.fromJson(map));
  }

  final ProductModel product;
}
