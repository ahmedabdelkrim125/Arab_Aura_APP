import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import '../../home/shell/home_colors.dart';

class CartSummary extends StatelessWidget {
  final int count;
  final num subtotal;
  final VoidCallback? onCheckout;

  const CartSummary({
    super.key,
    required this.count,
    required this.subtotal,
    this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 16.h),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: palette.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10.h,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${strings.subtotal} (${strings.cartItemsCount(count)})',
                    style: AppTextStyles.cardDescription(context),
                  ),
                  Text(
                    strings.priceLabel(subtotal),
                    style: AppTextStyles.cardTitle(context).copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: palette.brand,
                    ),
                  ),
                ],
              ),
              Text(
                strings.cartShippingNote,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 12.sp, color: palette.textSecondary),
              ),
              if (onCheckout != null) ...[
                SizedBox(height: 2.h),
                AppButton(
                  label: strings.proceedToCheckout,
                  onPressed: onCheckout,
                  height: 50.h,
                  radius: 14.r,
                  backgroundColor: palette.brand,
                  foregroundColor: palette.onBrand,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
