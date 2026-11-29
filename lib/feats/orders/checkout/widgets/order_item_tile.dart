import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../../home/shell/home_colors.dart';
import '../../../products/data/models/product_options.dart';
import '../../../products/widgets/product_image.dart';
import '../../data/logic/checkout_state.dart';

/// Product line shown in the review and confirm steps.
class OrderItemTile extends StatelessWidget {
  final CheckoutState state;

  const OrderItemTile({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final product = state.product;
    final color = product.colorOptionFor(state.args.color);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14.w,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: SizedBox(
            width: 84.w,
            height: 104.h,
            child: ProductImage(url: product.imageUrl),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.h,
            children: [
              if (product.brandName != null)
                Text(
                  product.brandName!,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
              Text(
                product.title(strings.isArabic),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle(
                  context,
                ).copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
              ),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  _Tag(text: '${strings.sizeLabel}: ${state.args.size}'),
                  _Tag(text: color.label(strings.isArabic), dot: color.color),
                ],
              ),
              Text(
                '${strings.priceLabel(product.price)}  ×  ${state.quantity}',
                style: AppTextStyles.cardTitle(context).copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: palette.brand,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color? dot;

  const _Tag({required this.text, this.dot});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: palette.fieldFill,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6.w,
        children: [
          if (dot != null)
            Container(
              width: 12.r,
              height: 12.r,
              decoration: BoxDecoration(
                color: dot,
                shape: BoxShape.circle,
                border: Border.all(color: palette.border),
              ),
            ),
          Text(
            text,
            style: AppTextStyles.caption(
              context,
            ).copyWith(fontSize: 12.sp, color: palette.text),
          ),
        ],
      ),
    );
  }
}
