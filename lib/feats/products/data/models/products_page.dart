import 'product_model.dart';

class ProductsPage {
  const ProductsPage({required this.items, required this.hasMore});

  final List<ProductModel> items;
  final bool hasMore;
}
