import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import '../../home/shell/home_colors.dart';
import '../../home/shell/shell_scope.dart';

class CartEmptyView extends StatelessWidget {
  const CartEmptyView({super.key});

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
            Icon(SolarIconsBold.cartLarge2, size: 64.r, color: palette.brand),
            Text(
              strings.cartEmptyTitle,
              style: AppTextStyles.cardTitle(context),
            ),
            Text(
              strings.cartEmptySubtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.cardDescription(context),
            ),
            SizedBox(height: 8.h),
            AppButton(
              label: strings.cartBrowse,
              onPressed: () => ShellScope.maybeOf(context)?.selectTab(0),
              width: 220.w,
              height: 52.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
          ],
        ),
      ),
    );
  }
}
