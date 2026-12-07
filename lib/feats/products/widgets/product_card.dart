import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../cart/widgets/add_to_cart_sheet.dart';
import '../../home/shell/home_colors.dart';
import '../data/models/product_model.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final radius = 20.r;

    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(radius - 1),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: product.heroTag,
                      child: ProductImage(url: product.imageUrl),
                    ),
                    if (product.hasDiscount)
                      PositionedDirectional(
                        top: 10.h,
                        start: 10.w,
                        child: _Badge(
                          label: '-${product.discountPercent}%',
                          gradient: palette.primaryGradient,
                          color: palette.onPrimary,
                        ),
                      ),
                    if (!product.inStock)
                      ColoredBox(
                        color: palette.background.withValues(alpha: 0.7),
                        child: Center(
                          child: Text(
                            strings.outOfStock,
                            style: AppTextStyles.caption(context).copyWith(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                              color: palette.brand,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 4.h,
                children: [
                  if (product.brandName != null)
                    Text(
                      product.brandName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 11.sp, color: palette.textSecondary),
                    ),
                  Text(
                    product.title(strings.isArabic),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardTitle(context).copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 8.w,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4.h,
                          children: [
                            Row(
                              spacing: 6.w,
                              children: [
                                Flexible(
                                  child: Text(
                                    strings.priceLabel(product.price),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardTitle(context)
                                        .copyWith(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w800,
                                          color: palette.brand,
                                        ),
                                  ),
                                ),
                                if (product.hasDiscount)
                                  Flexible(
                                    child: Text(
                                      strings.priceLabel(product.oldPrice!),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption(context)
                                          .copyWith(
                                            fontSize: 11.sp,
                                            color: palette.textSecondary,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            if (product.rating != null)
                              Row(
                                spacing: 4.w,
                                children: [
                                  Icon(
                                    SolarIconsBold.star,
                                    size: 14.r,
                                    color: const Color(0xFFF5A623),
                                  ),
                                  Text(
                                    product.rating!.toStringAsFixed(1),
                                    style: AppTextStyles.caption(
                                      context,
                                    ).copyWith(fontSize: 12.sp),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      if (product.inStock)
                        Material(
                          color: palette.brand,
                          borderRadius: BorderRadius.circular(12.r),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12.r),
                            onTap:
                                onAddToCart ??
                                () => AddToCartSheet.show(context, product),
                            child: Tooltip(
                              message: strings.addToCart,
                              child: SizedBox(
                                width: 34.r,
                                height: 34.r,
                                child: Icon(
                                  SolarIconsBold.cartPlus,
                                  size: 18.r,
                                  color: palette.onBrand,
                                ),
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

class _Badge extends StatelessWidget {
  final String label;
  final Gradient gradient;
  final Color color;

  const _Badge({
    required this.label,
    required this.gradient,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(
          context,
        ).copyWith(fontSize: 11.sp, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}
