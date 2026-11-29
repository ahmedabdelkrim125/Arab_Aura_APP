import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';

extension HomeColors on AppPalette {
  Color get brand => isDark ? text : primary;

  /// Readable foreground to place on top of [brand] (which is light in dark
  /// mode and navy in light mode).
  Color get onBrand => isDark ? background : onPrimary;
}
