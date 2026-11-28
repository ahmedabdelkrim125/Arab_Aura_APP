import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';

class ProductsEmptyView extends StatelessWidget {
  const ProductsEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12.h,
          children: [
            Icon(SolarIconsBold.box, size: 56.r, color: palette.brand),
            Text(
              strings.productsEmptyTitle,
              style: AppTextStyles.cardTitle(context),
            ),
            Text(
              strings.productsEmptySubtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.cardDescription(context),
            ),
          ],
        ),
      ),
    );
  }
}
