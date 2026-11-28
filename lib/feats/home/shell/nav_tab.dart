import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';

class NavTab {
  final IconData icon;
  final IconData activeIcon;
  final String Function(AppStrings strings) label;
  final WidgetBuilder page;

  const NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.page,
  });
}
