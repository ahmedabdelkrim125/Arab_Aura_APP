import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import '../../ai/widgets/ai_fashion_studio_sheet.dart';
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/checkout_args.dart';
import '../data/logic/product_details_cubit.dart';
import '../data/logic/product_details_state.dart';
import '../data/models/product_model.dart';
import '../data/models/product_options.dart';
import '../data/repo/products_repo.dart';
import '../widgets/circle_icon_button.dart';
import '../widgets/color_selector.dart';
import '../widgets/product_image.dart';
import '../widgets/product_reviews_section.dart';
import '../widgets/purchase_bar.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/size_selector.dart';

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
      bottomNavigationBar: const _BuyBar(),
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
                      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 24.h),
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
    final cubit = context.read<ProductDetailsCubit>();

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
        SizeSelector(
          sizes: product.sizeOptions,
          selected: state.selectedSize,
          onSelected: cubit.selectSize,
        ),
        ColorSelector(
          options: product.colorOptions,
          selected: state.selectedColor,
          onSelected: cubit.selectColor,
        ),
        Row(
          spacing: 10.w,
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => AiFashionStudioSheet.show(
                  context,
                  product,
                  tryOnMode: false,
                ),
                icon: Icon(SolarIconsOutline.magicStick_3, size: 18.r),
                label: Text(
                  strings.aiInsightsButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 8.w,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ),
            ),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => AiFashionStudioSheet.show(
                  context,
                  product,
                  tryOnMode: true,
                ),
                icon: Icon(SolarIconsOutline.tShirt, size: 18.r),
                label: Text(
                  strings.aiTryOnButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 8.w,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (product.inStock)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.quantity,
                style: AppTextStyles.cardTitle(
                  context,
                ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
              ),
              QuantityStepper(
                value: state.quantity,
                onIncrement: state.canIncrement ? cubit.increment : null,
                onDecrement: state.canDecrement ? cubit.decrement : null,
              ),
            ],
          ),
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
        ProductReviewsSection(
          productId: product.id,
          sizes: product.sizeOptions,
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

class _BuyBar extends StatelessWidget {
  const _BuyBar();

  void _buy(BuildContext context, ProductDetailsState state) {
    final strings = AppStrings.of(context);
    final size = state.selectedSize;
    final color = state.selectedColor;

    if (size == null || color == null) {
      AppSnackBar.warning(
        context,
        strings.selectionRequiredTitle,
        size == null ? strings.selectSizeFirst : strings.selectColorFirst,
      );
      return;
    }

    Navigator.of(context).pushNamed(
      AppRoutes.checkout,
      arguments: CheckoutArgs(
        product: state.product,
        size: size,
        color: color,
        quantity: state.quantity,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsCubit, ProductDetailsState>(
      builder: (context, state) => PurchaseBar(
        total: state.total,
        inStock: state.product.inStock,
        onBuy: () => _buy(context, state),
      ),
    );
  }
}
