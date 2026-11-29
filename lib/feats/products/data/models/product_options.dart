import 'package:flutter/material.dart';

import 'product_model.dart';

/// A selectable color. [value] is what gets sent to the API / shown in the
/// order; [color] is only used to paint the swatch and may be null when the
/// name can't be mapped to a real color (the UI then falls back to a text pill).
class ColorOption {
  const ColorOption({required this.value, this.color, this.labelEn});

  final String value;
  final Color? color;
  final String? labelEn;

  String label(bool isArabic) => isArabic ? value : (labelEn ?? value);

  factory ColorOption.fromApi(String raw) {
    final text = raw.trim();
    return ColorOption(value: text, color: _resolveColor(text));
  }
}

class ProductOptions {
  ProductOptions._();

  /// Used when the API returns no sizes for a product.
  static const List<String> fallbackSizes = ['S', 'M', 'L', 'XL'];

  /// Used when the API returns no colors for a product.
  /// TODO(api): remove once the backend returns real `colors` per product.
  static const List<ColorOption> fallbackColors = [
    ColorOption(value: 'أسود', labelEn: 'Black', color: Color(0xFF111111)),
    ColorOption(value: 'أبيض', labelEn: 'White', color: Color(0xFFF5F5F5)),
    ColorOption(value: 'كحلي', labelEn: 'Navy', color: Color(0xFF1B2A49)),
    ColorOption(value: 'بيج', labelEn: 'Beige', color: Color(0xFFD9C4A3)),
  ];

  static const int maxQuantity = 10;
}

extension ProductOptionsX on ProductModel {
  bool get hasApiSizes => sizes.isNotEmpty;
  bool get hasApiColors => colors.isNotEmpty;

  List<String> get sizeOptions =>
      hasApiSizes ? sizes : ProductOptions.fallbackSizes;

  List<ColorOption> get colorOptions => hasApiColors
      ? colors.map(ColorOption.fromApi).toList()
      : ProductOptions.fallbackColors;

  /// Resolves a stored color value back to its option (label + swatch).
  ColorOption colorOptionFor(String value) {
    for (final option in colorOptions) {
      if (option.value == value) return option;
    }
    return ColorOption.fromApi(value);
  }

  /// Highest quantity the customer can pick in one order.
  int get maxOrderQuantity {
    final available = stock;
    if (available == null) return ProductOptions.maxQuantity;
    if (available < 1) return 1;
    return available < ProductOptions.maxQuantity
        ? available
        : ProductOptions.maxQuantity;
  }
}

String _normalize(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();
}

// Order matters: more specific names (e.g. navy) must come before generic
// ones (e.g. blue) so "أزرق كحلي" resolves to navy.
final List<(List<String>, Color)> _knownColors = [
  (['كحلي', 'navy'], const Color(0xFF1B2A49)),
  (['اسود', 'black'], const Color(0xFF111111)),
  (['ابيض', 'white'], const Color(0xFFF5F5F5)),
  (['بيج', 'beige', 'كريمي', 'cream'], const Color(0xFFD9C4A3)),
  (['رمادي', 'gray', 'grey'], const Color(0xFF8A8F98)),
  (['ازرق', 'blue'], const Color(0xFF2F6FDE)),
  (['اخضر', 'green'], const Color(0xFF2E8B57)),
  (['زيتي', 'olive'], const Color(0xFF6B6B2F)),
  (['احمر', 'red'], const Color(0xFFD64545)),
  (['خمري', 'burgundy', 'maroon'], const Color(0xFF6D1F2F)),
  (['بني', 'brown'], const Color(0xFF7B4B2A)),
  (['جملي', 'camel'], const Color(0xFFC19A6B)),
  (['اصفر', 'yellow'], const Color(0xFFF2C94C)),
  (['برتقالي', 'orange'], const Color(0xFFF2994A)),
  (['وردي', 'pink'], const Color(0xFFE88DB0)),
  (['بنفسجي', 'purple'], const Color(0xFF8E5BD0)),
];

Color? _resolveColor(String raw) {
  final hex = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(raw.trim());
  if (hex != null) {
    return Color(0xFF000000 | int.parse(hex.group(1)!, radix: 16));
  }

  final text = _normalize(raw);
  for (final (names, color) in _knownColors) {
    for (final name in names) {
      if (text.contains(_normalize(name))) return color;
    }
  }
  return null;
}
