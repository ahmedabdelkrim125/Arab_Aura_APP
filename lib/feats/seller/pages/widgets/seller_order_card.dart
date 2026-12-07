import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../../../home/shell/home_colors.dart';
import '../../../orders/data/models/order_model.dart';

class SellerOrderCard extends StatelessWidget {
  const SellerOrderCard({
    super.key,
    required this.order,
    required this.isUpdating,
    required this.onConfirm,
    this.onTap,
  });

  final OrderModel order;
  final bool isUpdating;
  final VoidCallback onConfirm;
  final VoidCallback? onTap;

  bool get _needsAction =>
      order.status == 'pending' || order.status == 'processing';

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    final actionLabel = order.status == 'pending'
        ? strings.confirmOrderTitle
        : strings.markReadyCollection;

    final statusColor = switch (order.status) {
      'delivered' => palette.accent,
      'out_for_delivery' => AppColors.navyLight,
      'returned' => palette.error,
      _ => palette.brand,
    };

    final hint = switch (order.status) {
      'ready_for_collection' => strings.sellerHintReady,
      'collected_in_hub' => strings.sellerHintInHub,
      'out_for_delivery' => strings.sellerHintTransit,
      'delivered' => strings.sellerHintDelivered,
      _ => '',
    };

    return Material(
      color: palette.card,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: _needsAction
                  ? palette.brand.withValues(alpha: 0.45)
                  : palette.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.h,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    spacing: 6.w,
                    children: [
                      Text(
                        order.orderNumber,
                        style: AppTextStyles.cardTitle(
                          context,
                        ).copyWith(fontSize: 16.sp),
                      ),
                      if ((order.packageId ?? '').isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.fieldFill,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            order.packageId!,
                            style: AppTextStyles.caption(
                              context,
                            ).copyWith(fontSize: 10.sp),
                          ),
                        ),
                    ],
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Text(
                      OrderModel.localizedStatus(
                        order.status,
                        strings.isArabic,
                      ),
                      style: AppTextStyles.caption(context).copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${order.customerName} • ${order.city} • ${order.paymentMethod.toUpperCase()}',
                style: AppTextStyles.cardDescription(context),
              ),
              for (final item in order.items.take(3))
                Text(
                  '${item.productTitle} × ${item.quantity}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              if (!_needsAction && hint.isNotEmpty)
                Text(
                  hint,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(color: palette.accent),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    strings.priceLabel(order.totalAmount),
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: palette.brand),
                  ),
                  if (_needsAction)
                    SizedBox(
                      width: 170.w,
                      child: AppButton(
                        label: actionLabel,
                        isLoading: isUpdating,
                        onPressed: onConfirm,
                        height: 40.h,
                        radius: 12.r,
                        backgroundColor: palette.brand,
                        foregroundColor: palette.onBrand,
                        textStyle: AppTextStyles.caption(
                          context,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 4.w,
                      children: [
                        Text(
                          strings.viewOrderDetails,
                          style: AppTextStyles.caption(context).copyWith(
                            color: palette.brand,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(
                          SolarIconsOutline.altArrowLeft,
                          size: 14.r,
                          color: palette.brand,
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
