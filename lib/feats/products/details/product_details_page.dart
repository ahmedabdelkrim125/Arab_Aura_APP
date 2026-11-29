import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';
import '../data/logic/product_details_cubit.dart';
import '../data/logic/product_details_state.dart';
import '../data/models/product_model.dart';
import '../data/repo/products_repo.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/option_chips.dart';
import '../widgets/product_image.dart';

class ProductDetailsPage extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsPage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailsCubit>(
      create: (_) =>
          ProductDetailsCubit(getIt<ProductsRepo>(), product)..load(),
      child: const _ProductDetailsView(),
    );
  }
}

class _ProductDetailsView extends StatelessWidget {
  const _ProductDetailsView();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final media = MediaQuery.of(context);
    final imageHeight = media.size.height * 0.48;
    final overlap = 28.r;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: palette.background,
      body: BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
        builder: (context, state) {
          final product = state.product;
          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: imageHeight + overlap,
                child: Hero(
                  tag: product.heroTag,
                  child: ProductImage(url: product.imageUrl),
                ),
              ),
              SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: imageHeight),
                    Container(
                      width: double.infinity,
                      constraints: BoxConstraints(
                        minHeight: media.size.height - imageHeight,
                      ),
                      padding: EdgeInsets.fromLTRB(
                        24.w,
                        24.h,
                        24.w,
                        32.h + media.padding.bottom,
                      ),
                      decoration: BoxDecoration(
                        color: palette.background,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(overlap),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 24,
                            offset: const Offset(0, -6),
                          ),
                        ],
                      ),
                      child: _Content(state: state),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: media.padding.top + 8.h,
                start: 16.w,
                child: CircleIconButton(
                  icon: isRtl
                      ? SolarIconsOutline.arrowRight
                      : SolarIconsOutline.arrowLeft,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  final ProductDetailsState state;

  const _Content({required this.state});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final product = state.product;
    final description = product.description(strings.isArabic);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16.h,
      children: [
        if (product.brandName != null)
          Text(
            product.brandName!,
            style: AppTextStyles.caption(
              context,
            ).copyWith(fontSize: 13.sp, color: palette.textSecondary),
          ),
        Text(
          product.title(strings.isArabic),
          style: AppTextStyles.cardTitle(
            context,
          ).copyWith(fontSize: 24.sp, fontWeight: FontWeight.w800, height: 1.3),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: 12.w,
          children: [
            Text(
              strings.priceLabel(product.price),
              style: AppTextStyles.cardTitle(context).copyWith(
                fontSize: 24.sp,
                fontWeight: FontWeight.w800,
                color: palette.brand,
              ),
            ),
            if (product.hasDiscount) ...[
              Text(
                strings.priceLabel(product.oldPrice!),
                style: AppTextStyles.caption(context).copyWith(
                  fontSize: 15.sp,
                  color: palette.textSecondary,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: palette.primaryGradient,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  '-${product.discountPercent}%',
                  style: AppTextStyles.caption(context).copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: palette.onPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
        Row(
          spacing: 16.w,
          children: [
            if (product.rating != null)
              Row(
                spacing: 4.w,
                children: [
                  Icon(
                    SolarIconsBold.star,
                    size: 18.r,
                    color: const Color(0xFFF5A623),
                  ),
                  Text(
                    product.rating!.toStringAsFixed(1),
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(fontSize: 14.sp),
                  ),
                ],
              ),
            _StockLabel(product: product),
          ],
        ),
        if (product.material != null)
          Row(
            spacing: 6.w,
            children: [
              Text(
                '${strings.productMaterial}:',
                style: AppTextStyles.cardDescription(context),
              ),
              Text(
                product.material!,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 14.sp, color: palette.brand),
              ),
            ],
          ),
        if (description != null)
          _Section(title: strings.productDescription, body: description)
        else if (state.status == ProductDetailsStatus.loading)
          const _DescriptionSkeleton(),
        if (product.sizes.isNotEmpty)
          OptionChips(title: strings.productSizes, values: product.sizes),
        if (product.colors.isNotEmpty)
          OptionChips(title: strings.productColors, values: product.colors),
        if (state.status == ProductDetailsStatus.failed)
          Row(
            spacing: 8.w,
            children: [
              Flexible(
                child: Text(
                  strings.productDetailsFailed,
                  style: AppTextStyles.cardDescription(context),
                ),
              ),
              GestureDetector(
                onTap: context.read<ProductDetailsCubit>().load,
                child: Text(strings.retry, style: AppTextStyles.link(context)),
              ),
            ],
          ),
      ],
    );
  }
}

class _StockLabel extends StatelessWidget {
  final ProductModel product;

  const _StockLabel({required this.product});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final stock = product.stock;

    final String text;
    final Color color;
    if (!product.inStock) {
      text = strings.outOfStock;
      color = palette.error;
    } else if (stock != null && stock <= 5) {
      text = strings.productLowStock(stock);
      color = palette.error;
    } else {
      text = strings.productInStock;
      color = palette.textSecondary;
    }

    return Text(
      text,
      style: AppTextStyles.caption(
        context,
      ).copyWith(fontSize: 13.sp, color: color),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;

  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.h,
      children: [
        Text(
          title,
          style: AppTextStyles.cardTitle(
            context,
          ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        Text(
          body,
          style: AppTextStyles.cardDescription(
            context,
          ).copyWith(fontSize: 14.sp, height: 1.6),
        ),
      ],
    );
  }
}

class _DescriptionSkeleton extends StatelessWidget {
  const _DescriptionSkeleton();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    Widget bar(double widthFactor) {
      return FractionallySizedBox(
        widthFactor: widthFactor,
        child: Container(
          height: 12.h,
          decoration: BoxDecoration(
            color: palette.fieldFill,
            borderRadius: BorderRadius.circular(6.r),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.h,
      children: [bar(1), bar(0.92), bar(0.6)],
    );
  }
}
