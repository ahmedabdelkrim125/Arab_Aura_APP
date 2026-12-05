import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../../home/shell/home_colors.dart';
import '../../../products/data/models/product_options.dart';
import '../../../products/widgets/product_image.dart';
import '../../data/logic/checkout_state.dart';

/// Product line(s) shown in the review and confirm steps.
class OrderItemTile extends StatelessWidget {
  final CheckoutState state;

  const OrderItemTile({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isCartCheckout) {
      return Column(
        spacing: 14.h,
        children: [
          for (var i = 0; i < state.cartItems.length; i++) ...[
            if (i > 0) Divider(height: 1, color: context.colors.border),
            _SingleTile(
              imageUrl: state.cartItems[i].imageUrl,
              brandName: state.cartItems[i].brandName,
              title: state.cartItems[i].title(AppStrings.of(context).isArabic),
              size: state.cartItems[i].size,
              colorValue: state.cartItems[i].color,
              price: state.cartItems[i].price,
              quantity: state.cartItems[i].quantity,
            ),
          ],
        ],
      );
    }

    final product = state.product!;
    return _SingleTile(
      imageUrl: product.imageUrl,
      brandName: product.brandName,
      title: product.title(AppStrings.of(context).isArabic),
      size: state.args.size,
      colorValue: state.args.color,
      price: product.price,
      quantity: state.quantity,
    );
  }
}

class _SingleTile extends StatelessWidget {
  final String? imageUrl;
  final String? brandName;
  final String title;
  final String size;
  final String colorValue;
  final num price;
  final int quantity;

  const _SingleTile({
    required this.imageUrl,
    required this.brandName,
    required this.title,
    required this.size,
    required this.colorValue,
    required this.price,
    required this.quantity,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final color = ColorOption.fromApi(colorValue);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14.w,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14.r),
          child: SizedBox(
            width: 84.w,
            height: 104.h,
            child: ProductImage(url: imageUrl),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.h,
            children: [
              if (brandName != null)
                Text(
                  brandName!,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
              Text(
                title,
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
                  _Tag(text: '${strings.sizeLabel}: $size'),
                  _Tag(text: color.label(strings.isArabic), dot: color.color),
                ],
              ),
              Text(
                '${strings.priceLabel(price)}  ×  $quantity',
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
