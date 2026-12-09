import 'dart:convert';

/// One product parsed from an import file.
class ProductImportItem {
  const ProductImportItem({
    required this.index,
    required this.titleAr,
    required this.titleEn,
    required this.category,
    required this.price,
    required this.stock,
    required this.image,
    required this.descriptionAr,
    required this.sizes,
    required this.colors,
    this.oldPrice,
  });

  /// 1-based position in the file (for error messages).
  final int index;
  final String titleAr;
  final String titleEn;
  final String category;
  final num price;
  final num? oldPrice;
  final int stock;
  final String image;
  final String descriptionAr;
  final List<String> sizes;
  final List<String> colors;

  /// Normalised key used to detect duplicates.
  String get dedupeKey => normalizeTitle(titleAr);

  static String normalizeTitle(String v) =>
      v.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

enum ProductImportIssueReason {
  notAnObject,
  missingTitle,
  missingCategory,
  invalidPrice,
  invalidStock,
}

class ProductImportIssue {
  const ProductImportIssue(this.index, this.reason);

  final int index;
  final ProductImportIssueReason reason;
}

enum ProductImportFileError { invalidJson, noProducts, tooMany }

class ProductImportParseResult {
  const ProductImportParseResult({
    this.items = const [],
    this.issues = const [],
    this.fileError,
  });

  final List<ProductImportItem> items;
  final List<ProductImportIssue> issues;
  final ProductImportFileError? fileError;

  int get total => items.length + issues.length;
}

/// Parses a JSON file into products.
///
/// Accepted shapes: a top-level array, or an object holding the array under
/// `products`, `items` or `data`. Field names are forgiving: `titleAr` also
/// matches `title_ar`, `nameAr`, `title`, `name`; `image` also matches
/// `imageUrl` or the first entry of `images`; and so on. Required: an Arabic
/// title, a category and a positive price. A missing `stock` defaults to
/// [defaultStock].
class ProductImportParser {
  ProductImportParser._();

  static const int maxProducts = 500;
  static const int defaultStock = 10;

  static ProductImportParseResult parse(String source) {
    final dynamic root;
    try {
      root = jsonDecode(source.replaceFirst('\uFEFF', ''));
    } catch (_) {
      return const ProductImportParseResult(
        fileError: ProductImportFileError.invalidJson,
      );
    }

    List<dynamic>? list;
    if (root is List) {
      list = root;
    } else if (root is Map) {
      for (final key in const ['products', 'items', 'data']) {
        if (root[key] is List) {
          list = root[key] as List;
          break;
        }
      }
    }
    if (list == null || list.isEmpty) {
      return const ProductImportParseResult(
        fileError: ProductImportFileError.noProducts,
      );
    }
    if (list.length > maxProducts) {
      return const ProductImportParseResult(
        fileError: ProductImportFileError.tooMany,
      );
    }

    final items = <ProductImportItem>[];
    final issues = <ProductImportIssue>[];
    for (var i = 0; i < list.length; i++) {
      final index = i + 1;
      final raw = list[i];
      if (raw is! Map) {
        issues.add(
          ProductImportIssue(index, ProductImportIssueReason.notAnObject),
        );
        continue;
      }
      final map = Map<String, dynamic>.from(raw);

      final titleAr = _text(map, const [
        'titleAr',
        'title_ar',
        'nameAr',
        'name_ar',
        'title',
        'name',
      ]);
      if (titleAr.isEmpty) {
        issues.add(
          ProductImportIssue(index, ProductImportIssueReason.missingTitle),
        );
        continue;
      }
      final category = _text(map, const ['category', 'categoryId', 'type']);
      if (category.isEmpty) {
        issues.add(
          ProductImportIssue(index, ProductImportIssueReason.missingCategory),
        );
        continue;
      }
      final price = _number(map, const ['price', 'salePrice']);
      if (price == null || price <= 0) {
        issues.add(
          ProductImportIssue(index, ProductImportIssueReason.invalidPrice),
        );
        continue;
      }
      final stockRaw = _number(map, const ['stock', 'quantity', 'qty']);
      if (stockRaw != null && stockRaw < 0) {
        issues.add(
          ProductImportIssue(index, ProductImportIssueReason.invalidStock),
        );
        continue;
      }
      final oldPrice = _number(map, const [
        'oldPrice',
        'old_price',
        'originalPrice',
        'compareAtPrice',
      ]);

      var image = _text(map, const [
        'image',
        'imageUrl',
        'image_url',
        'thumbnail',
      ]);
      if (image.isEmpty && map['images'] is List) {
        final images = map['images'] as List;
        if (images.isNotEmpty && images.first is String) {
          image = (images.first as String).trim();
        }
      }

      items.add(
        ProductImportItem(
          index: index,
          titleAr: titleAr,
          titleEn: _text(map, const [
            'titleEn',
            'title_en',
            'nameEn',
            'name_en',
          ]),
          category: category,
          price: price,
          oldPrice: oldPrice != null && oldPrice > price ? oldPrice : null,
          stock: (stockRaw ?? defaultStock).round(),
          image: image,
          descriptionAr: _text(map, const [
            'descriptionAr',
            'description_ar',
            'description',
            'desc',
          ]),
          sizes: _list(map['sizes']),
          colors: _list(map['colors']),
        ),
      );
    }

    return ProductImportParseResult(items: items, issues: issues);
  }

  static String _text(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
      if (v is num) return v.toString();
    }
    return '';
  }

  static num? _number(Map<String, dynamic> m, List<String> keys) {
    for (final k in keys) {
      final v = m[k];
      if (v is num) return v;
      if (v is String) {
        const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
        var s = v.trim().replaceAll(',', '.');
        for (var i = 0; i < arabicDigits.length; i++) {
          s = s.replaceAll(arabicDigits[i], '$i');
        }
        final parsed = num.tryParse(s);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static List<String> _list(dynamic v) {
    if (v is List) {
      return v
          .map((e) => '$e'.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    }
    if (v is String) {
      return v
          .split(RegExp('[,،]'))
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet()
          .toList();
    }
    return const [];
  }
}
