class ProductCategory {
  const ProductCategory({required this.id, this.nameAr, this.nameEn});

  static const ProductCategory all = ProductCategory(
    id: 'all',
    nameAr: 'الكل',
    nameEn: 'All',
  );

  static const Map<String, String> _arabicNames = {
    'men_tshirts': 'تيشيرتات',
    'men_shirts': 'قمصان',
    'men_pants': 'بناطيل',
    'women_dresses': 'فساتين',
    'accessories': 'إكسسوارات',
    'shoes': 'أحذية',
  };

  static ProductCategory? tryParse(dynamic raw) {
    if (raw is String) {
      final id = raw.trim();
      return id.isEmpty ? null : ProductCategory(id: id);
    }
    if (raw is Map) {
      final id = _first(raw, const [
        'id',
        'value',
        'slug',
        'key',
        'name',
        '_id',
      ]);
      if (id == null) return null;
      return ProductCategory(
        id: id,
        nameAr: _first(raw, const ['nameAr', 'titleAr', 'labelAr']),
        nameEn: _first(raw, const [
          'nameEn',
          'titleEn',
          'labelEn',
          'name',
          'label',
        ]),
      );
    }
    return null;
  }

  static String? _first(Map<dynamic, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  final String id;
  final String? nameAr;
  final String? nameEn;

  String label(bool isArabic) {
    final preferred = isArabic ? nameAr : nameEn;
    final fallback = isArabic ? nameEn : nameAr;
    return preferred ??
        fallback ??
        (isArabic ? _arabicNames[id] : null) ??
        _humanize(id);
  }

  static String _humanize(String id) {
    final words = id.replaceAll(RegExp(r'[_\-]+'), ' ').trim().split(' ');
    return words
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  bool operator ==(Object other) => other is ProductCategory && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
