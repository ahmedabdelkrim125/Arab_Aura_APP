import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../home/shell/home_colors.dart';
import '../../products/widgets/product_image.dart';
import '../data/models/order_model.dart';
import 'order_progress_track.dart';

/// Shipping order card styled after modern parcel-tracking apps while using
/// Arab Aura's palette and typography.
class ShippingOrderCard extends StatelessWidget {
  const ShippingOrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  final OrderModel order;
  final VoidCallback onTap;

  Color _ribbonColor(AppPalette palette) {
    return switch (order.status) {
      'out_for_delivery' => palette.isDark ? palette.accent : AppColors.navyLight,
      'delivered' => palette.accent,
      'returned' => palette.error,
      _ => palette.brand,
    };
  }

  String _ribbonText(AppStrings strings) {
    return switch (order.status) {
      'out_for_delivery' => strings.isArabic ? 'في الطريق' : 'TRANSIT',
      'delivered' => strings.isArabic ? 'تم التسليم' : 'DELIVERED',
      'returned' => strings.isArabic ? 'مرتجع' : 'RETURNED',
      _ => strings.isArabic ? 'تجهيز' : 'PROCESS',
    };
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '--';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final m = months[(dt.month - 1).clamp(0, 11)];
    return '${dt.day} $m ${dt.year % 100}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final isDelivered = order.status == 'delivered';
    final firstItem = order.items.isEmpty ? null : order.items.first;
    final extraCount = order.items.length > 1 ? order.items.length - 1 : 0;
    final subtitle = firstItem == null
        ? OrderModel.localizedStatus(order.status, strings.isArabic)
        : extraCount > 0
        ? '${firstItem.productTitle} (+$extraCount)'
        : firstItem.productTitle;
    final etaHint = switch (order.status) {
      'out_for_delivery' => strings.isArabic ? 'في الطريق إليك' : 'On the way',
      'collected_in_hub' || 'ready_for_collection' =>
        strings.isArabic ? 'في مركز التجميع' : 'At Micro-Hub',
      'delivered' => null,
      _ => strings.isArabic ? 'قيد التجهيز' : 'Processing',
    };
    final fromText = (order.hubCity?.isNotEmpty ?? false)
        ? order.hubCity!
        : (order.hubName?.isNotEmpty ?? false)
        ? order.hubName!
        : (strings.isArabic ? 'مركز التجميع' : 'Arab Aura Hub');

    return ClipRRect(
      borderRadius: BorderRadius.circular(22.r),
      child: Material(
        color: palette.card,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22.r),
              border: Border.all(color: palette.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: palette.isDark ? 0.22 : 0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                PositionedDirectional(
                  end: -6.w,
                  bottom: -6.h,
                  child: const _ParcelCornerGraphic(),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 14.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14.h,
                    children: [
                      Row(
                        spacing: 12.w,
                        children: [
                          Container(
                            width: 52.r,
                            height: 52.r,
                            decoration: BoxDecoration(
                              color: palette.fieldFill,
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(color: palette.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: (firstItem?.imageUrl?.isNotEmpty ?? false)
                                ? ProductImage(url: firstItem!.imageUrl)
                                : Icon(
                                    SolarIconsBold.box,
                                    size: 26.r,
                                    color: palette.brand,
                                  ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(end: 42.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 3.h,
                                children: [
                                  Text(
                                    'ID: ${order.orderNumber}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardTitle(context)
                                        .copyWith(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption(context)
                                        .copyWith(fontSize: 12.sp),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      OrderProgressTrack(
                        status: order.status,
                        etaText: etaHint,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _EndpointBlock(
                              label: strings.fromLabel,
                              place: fromText,
                              sub: _formatDate(order.createdAt),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: _EndpointBlock(
                              label: strings.toLabel,
                              place: '${order.city}, ${order.governorate}',
                              sub: strings.priceLabel(order.totalAmount),
                            ),
                          ),
                          SizedBox(width: 44.w),
                        ],
                      ),
                      Row(
                        children: [
                          if (!isDelivered &&
                              (order.otpCode?.isNotEmpty ?? false))
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 5.h,
                              ),
                              decoration: BoxDecoration(
                                color: palette.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: palette.accent.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6.w,
                                children: [
                                  Icon(
                                    SolarIconsBold.shieldKeyhole,
                                    size: 14.r,
                                    color: palette.accent,
                                  ),
                                  Text(
                                    'OTP: ${order.otpCode}',
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: palette.accent,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          const Spacer(),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: palette.brand.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 5.w,
                              children: [
                                Icon(
                                  SolarIconsBold.mapPointWave,
                                  size: 14.r,
                                  color: palette.brand,
                                ),
                                Text(
                                  strings.openTrackMap,
                                  style: AppTextStyles.caption(context)
                                      .copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: palette.brand,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: 14.h,
                  end: -34.w,
                  child: Transform.rotate(
                    angle: isRtl ? -0.785 : 0.785,
                    child: Container(
                      width: 124.w,
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      color: _ribbonColor(palette),
                      alignment: Alignment.center,
                      child: Text(
                        _ribbonText(strings),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.7,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EndpointBlock extends StatelessWidget {
  const _EndpointBlock({
    required this.label,
    required this.place,
    required this.sub,
  });

  final String label;
  final String place;
  final String sub;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2.h,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTextStyles.caption(context).copyWith(
            fontSize: 10.sp,
            fontWeight: FontWeight.w700,
            color: palette.textSecondary,
          ),
        ),
        Text(
          place,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.fieldLabel(context).copyWith(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          sub,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption(context).copyWith(
            fontSize: 11.sp,
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ParcelCornerGraphic extends StatelessWidget {
  const _ParcelCornerGraphic();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return SizedBox(
      width: 68.r,
      height: 58.r,
      child: Opacity(
        opacity: 0.18,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Positioned(
              right: 22.r,
              bottom: 6.r,
              child: Icon(
                Icons.inventory_2_rounded,
                size: 36.r,
                color: palette.accent,
              ),
            ),
            Positioned(
              right: 2.r,
              bottom: 0,
              child: Icon(
                Icons.inventory_2_rounded,
                size: 46.r,
                color: palette.brand,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
