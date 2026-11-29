import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';

extension HomeColors on AppPalette {
  Color get brand => isDark ? text : primary;
}
