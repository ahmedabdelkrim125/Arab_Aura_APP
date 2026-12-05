import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import '../../home/shell/home_colors.dart';
import '../../products/data/models/product_model.dart';
import '../../products/data/models/product_options.dart';
import '../../products/widgets/color_selector.dart';
import '../../products/widgets/product_image.dart';
import '../../products/widgets/quantity_stepper.dart';
import '../../products/widgets/size_selector.dart';
import '../data/logic/cart_cubit.dart';

class AddToCartSheet extends StatefulWidget {
  final ProductModel product;

  const AddToCartSheet({super.key, required this.product});

  static Future<void> show(BuildContext context, ProductModel product) async {
    final strings = AppStrings.of(context);
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddToCartSheet(product: product),
    );
    if (added != true || !context.mounted) return;
    AppSnackBar.success(
      context,
      strings.addedToCart,
      product.title(strings.isArabic),
    );
  }

  @override
  State<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<AddToCartSheet> {
  String? _size;
  String? _color;
  int _quantity = 1;

  Future<void> _add() async {
    final strings = AppStrings.of(context);
    if (_size == null) {
      AppSnackBar.warning(
        context,
        strings.selectionRequiredTitle,
        strings.selectSizeFirst,
      );
      return;
    }
    if (_color == null) {
      AppSnackBar.warning(
        context,
        strings.selectionRequiredTitle,
        strings.selectColorFirst,
      );
      return;
    }
    await getIt<CartCubit>().add(
      widget.product,
      size: _size!,
      color: _color!,
      quantity: _quantity,
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final product = widget.product;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 22.h,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            Row(
              spacing: 14.w,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: SizedBox(
                    width: 64.r,
                    height: 76.r,
                    child: ProductImage(url: product.imageUrl),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4.h,
                    children: [
                      Text(
                        product.title(strings.isArabic),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle(context).copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        strings.priceLabel(product.price),
                        style: AppTextStyles.cardTitle(context).copyWith(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w800,
                          color: palette.brand,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizeSelector(
              sizes: product.sizeOptions,
              selected: _size,
              onSelected: (value) => setState(() => _size = value),
            ),
            ColorSelector(
              options: product.colorOptions,
              selected: _color,
              onSelected: (value) => setState(() => _color = value),
            ),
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
                  value: _quantity,
                  onIncrement: _quantity < product.maxOrderQuantity
                      ? () => setState(() => _quantity++)
                      : null,
                  onDecrement: _quantity > 1
                      ? () => setState(() => _quantity--)
                      : null,
                ),
              ],
            ),
            AppButton(
              label: strings.addToCart,
              onPressed: _add,
              height: 54.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
          ],
        ),
      ),
    );
  }
}
