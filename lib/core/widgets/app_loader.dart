import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:shimmer/shimmer.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../feats/home/shell/home_colors.dart';

/// Standard animated loader backed by `loading_animation_widget`.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.color,
    this.size = 38,
    this.inline = false,
  });

  final Color? color;
  final double size;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final widget = LoadingAnimationWidget.staggeredDotsWave(
      color: color ?? palette.brand,
      size: size,
    );
    return inline ? widget : Center(child: widget);
  }
}

/// Standard shimmer container backed by the `shimmer` package.
class AppShimmer extends StatelessWidget {
  const AppShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Shimmer.fromColors(
      baseColor: palette.fieldFill,
      highlightColor: palette.isDark
          ? palette.border.withValues(alpha: 0.7)
          : Colors.white,
      child: child,
    );
  }
}

/// Shimmer placeholder list used while orders are loading.
class OrdersListSkeleton extends StatelessWidget {
  const OrdersListSkeleton({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return AppShimmer(
      child: Column(
        spacing: 12.h,
        children: [
          for (var i = 0; i < count; i++)
            Container(
              height: 156.h,
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(22.r),
                border: Border.all(color: palette.border),
              ),
            ),
        ],
      ),
    );
  }
}
