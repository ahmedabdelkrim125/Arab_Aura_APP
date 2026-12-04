import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../orders/data/models/checkout_args.dart';
import 'data/logic/cart_cubit.dart';
import 'data/logic/cart_state.dart';
import 'widgets/cart_empty_view.dart';
import 'widgets/cart_item_tile.dart';
import 'widgets/cart_summary.dart';
import '../home/shell/home_colors.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final cubit = getIt<CartCubit>();

    return SafeArea(
      bottom: false,
      child: BlocBuilder<CartCubit, CartState>(
        bloc: cubit,
        builder: (context, state) {
          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.navCart,
                        style: AppTextStyles.authTitle(
                          context,
                        ).copyWith(fontSize: 26.sp),
                      ),
                    ),
                    if (!state.isEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 6.h,
                        ),
                        decoration: BoxDecoration(
                          color: palette.brand.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Text(
                          strings.cartItemsCount(state.count),
                          style: AppTextStyles.caption(context).copyWith(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: palette.brand,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: !state.loaded
                    ? const SizedBox.shrink()
                    : state.isEmpty
                    ? const CartEmptyView()
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                        itemCount: state.items.length,
                        separatorBuilder: (_, _) => SizedBox(height: 12.h),
                        itemBuilder: (context, index) {
                          final item = state.items[index];
                          return CartItemTile(
                            key: ValueKey<String>(item.key),
                            item: item,
                            onQuantityChanged: (value) =>
                                cubit.setQuantity(item.key, value),
                            onRemove: () => cubit.remove(item.key),
                          );
                        },
                      ),
              ),
              if (state.loaded && !state.isEmpty)
                CartSummary(
                  count: state.count,
                  subtotal: state.subtotal,
                  onCheckout: () => Navigator.of(context).pushNamed(
                    AppRoutes.checkout,
                    arguments: CheckoutArgs.fromCart(state.items),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
