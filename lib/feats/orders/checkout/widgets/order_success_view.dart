import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../../../home/shell/home_colors.dart';

class OrderSuccessView extends StatelessWidget {
  final String? orderNumber;
  final VoidCallback onContinue;

  const OrderSuccessView({
    super.key,
    required this.orderNumber,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 16.h,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.5, end: 1),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutBack,
                      builder: (context, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: Icon(
                        SolarIconsBold.checkCircle,
                        size: 96.r,
                        color: palette.accent,
                      ),
                    ),
                    Text(
                      strings.orderPlacedTitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle(
                        context,
                      ).copyWith(fontSize: 24.sp, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      strings.orderPlacedSubtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardDescription(
                        context,
                      ).copyWith(fontSize: 14.sp),
                    ),
                    if (orderNumber != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8.w,
                          children: [
                            Text(
                              '${strings.orderNumberLabel}:',
                              style: AppTextStyles.caption(context),
                            ),
                            Flexible(
                              child: Text(
                                orderNumber!,
                                style: AppTextStyles.cardTitle(context)
                                    .copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                      color: palette.brand,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          AppButton(
            label: strings.continueShopping,
            onPressed: onContinue,
            backgroundColor: palette.brand,
            foregroundColor: palette.onBrand,
          ),
        ],
      ),
    );
  }
}
