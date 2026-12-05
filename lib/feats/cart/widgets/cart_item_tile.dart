import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';
import '../../products/data/models/product_options.dart';
import '../../products/widgets/product_image.dart';
import '../../products/widgets/quantity_stepper.dart';
import '../data/models/cart_item.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onRemove;

  const CartItemTile({
    super.key,
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final colorOption = ColorOption.fromApi(item.color);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: EdgeInsets.all(12.r),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14.r),
              child: SizedBox(
                width: 88.w,
                height: 112.h,
                child: ProductImage(url: item.imageUrl),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8.h,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2.h,
                          children: [
                            if (item.brandName != null)
                              Text(
                                item.brandName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.caption(context).copyWith(
                                  fontSize: 11.sp,
                                  color: palette.textSecondary,
                                ),
                              ),
                            Text(
                              item.title(strings.isArabic),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.cardTitle(context).copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: onRemove,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: EdgeInsets.all(4.r),
                          child: Icon(
                            SolarIconsOutline.trashBin2,
                            size: 20.r,
                            color: palette.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 6.h,
                    children: [
                      _InfoChip(label: '${strings.sizeLabel}: ${item.size}'),
                      _InfoChip(
                        label: colorOption.label(strings.isArabic),
                        dot: colorOption.color,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      QuantityStepper(
                        value: item.quantity,
                        onIncrement: item.quantity < item.maxQuantity
                            ? () => onQuantityChanged(item.quantity + 1)
                            : null,
                        onDecrement: item.quantity > 1
                            ? () => onQuantityChanged(item.quantity - 1)
                            : null,
                      ),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: 8.w),
                          child: Text(
                            strings.priceLabel(item.lineTotal),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle(context).copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: palette.brand,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final Color? dot;

  const _InfoChip({required this.label, this.dot});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: palette.fieldFill,
        borderRadius: BorderRadius.circular(10.r),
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
            label,
            style: AppTextStyles.caption(
              context,
            ).copyWith(fontSize: 12.sp, color: palette.brand),
          ),
        ],
      ),
    );
  }
}
