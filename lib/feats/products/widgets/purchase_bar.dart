import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../../home/shell/home_colors.dart';

/// Sticky bottom bar of the product page: running total + "Buy now".
class PurchaseBar extends StatelessWidget {
  final num total;
  final bool inStock;
  final VoidCallback onBuy;

  const PurchaseBar({
    super.key,
    required this.total,
    required this.inStock,
    required this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      padding: EdgeInsets.fromLTRB(
        24.w,
        14.h,
        24.w,
        14.h + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(top: BorderSide(color: palette.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        spacing: 16.w,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.total,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 12.sp, color: palette.textSecondary),
              ),
              Text(
                strings.priceLabel(total),
                style: AppTextStyles.cardTitle(context).copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.brand,
                ),
              ),
            ],
          ),
          Expanded(
            child: AppButton(
              label: inStock ? strings.buyNow : strings.outOfStock,
              onPressed: inStock ? onBuy : null,
              height: 52.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
          ),
        ],
      ),
    );
  }
}
