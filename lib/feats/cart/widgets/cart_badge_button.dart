import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';
import '../../home/shell/shell_scope.dart';
import '../data/logic/cart_cubit.dart';
import '../data/logic/cart_state.dart';

class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return BlocBuilder<CartCubit, CartState>(
      bloc: getIt<CartCubit>(),
      buildWhen: (previous, current) => previous.count != current.count,
      builder: (context, state) {
        return GestureDetector(
          onTap: () => ShellScope.maybeOf(context)?.selectTab(customerCartTab),
          child: SizedBox(
            width: 52.r,
            height: 52.r,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Icon(
                      SolarIconsOutline.cartLarge2,
                      size: 24.r,
                      color: palette.brand,
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: -6.r,
                  end: -6.r,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutBack,
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: state.count == 0
                        ? const SizedBox.shrink(key: ValueKey<int>(0))
                        : _CountBadge(
                            key: ValueKey<int>(state.count),
                            count: state.count,
                          ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CountBadge extends StatelessWidget {
  final int count;

  const _CountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      constraints: BoxConstraints(minWidth: 22.r, minHeight: 22.r),
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: palette.brand,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: palette.background, width: 2),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        style: AppTextStyles.caption(context).copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w800,
          color: palette.onBrand,
          height: 1.1,
        ),
      ),
    );
  }
}
