import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';

import '../../../../core/const/app_colors.dart';
import '../../../../core/const/app_images.dart';

enum UserRole {
  collector(
    icon: SolarIconsBold.buildings,
    accent: AppColors.collectorAccent,
    signupRoute: AppRoutes.collectorSignup,
  ),
  courier(
    image: AppImages.roleCourier,
    imageAlignment: Alignment(0.18, 1),
    accent: AppColors.courierAccent,
    signupRoute: AppRoutes.courierSignup,
  ),
  customer(
    image: AppImages.roleCustomer,
    imageAlignment: Alignment(0.28, 1),
    accent: AppColors.customerAccent,
    signupRoute: AppRoutes.customerSignup,
  );

  const UserRole({
    this.image,
    this.imageAlignment = Alignment.bottomCenter,
    this.icon,
    required this.accent,
    required this.signupRoute,
  });

  /// Illustration shown on the role card. Roles without artwork (e.g. the
  /// collector) fall back to [icon].
  final String? image;
  final Alignment imageAlignment;
  final IconData? icon;
  final Color accent;
  final String signupRoute;

  String title(AppStrings strings) {
    return switch (this) {
      UserRole.collector => strings.roleCollectorTitle,
      UserRole.courier => strings.roleCourierTitle,
      UserRole.customer => strings.roleCustomerTitle,
    };
  }

  String description(AppStrings strings) {
    return switch (this) {
      UserRole.collector => strings.roleCollectorDescription,
      UserRole.courier => strings.roleCourierDescription,
      UserRole.customer => strings.roleCustomerDescription,
    };
  }

  Color background(AppPalette palette) {
    return switch (this) {
      UserRole.collector => palette.collectorBackground,
      UserRole.courier => palette.courierBackground,
      UserRole.customer => palette.customerBackground,
    };
  }

  Color border(AppPalette palette) {
    return switch (this) {
      UserRole.collector => palette.collectorBorder,
      UserRole.courier => palette.courierBorder,
      UserRole.customer => palette.customerBorder,
    };
  }
}
