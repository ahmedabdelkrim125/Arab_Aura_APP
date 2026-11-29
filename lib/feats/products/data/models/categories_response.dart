import 'product_category.dart';

class CategoriesResponse {
  const CategoriesResponse({required this.categories});

  factory CategoriesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final dataMap = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final rawList =
        <dynamic>[
          data,
          dataMap['categories'],
          json['categories'],
        ].whereType<List<dynamic>>().firstOrNull ??
        const <dynamic>[];
    final seen = <String>{};
    final categories = <ProductCategory>[];
    for (final raw in rawList) {
      final category = ProductCategory.tryParse(raw);
      if (category != null && seen.add(category.id)) categories.add(category);
    }
    return CategoriesResponse(categories: categories);
  }

  final List<ProductCategory> categories;
}
