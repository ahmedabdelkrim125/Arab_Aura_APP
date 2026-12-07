import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';

import '../../../home/shell/home_colors.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/widgets/order_progress_track.dart';
import '../../../products/widgets/product_image.dart';

/// Full-details bottom sheet for a seller brand order returned by
/// `GET /seller/orders`.
class SellerOrderDetailsSheet extends StatelessWidget {
  const SellerOrderDetailsSheet({
    super.key,
    required this.order,
    required this.onConfirm,
  });

  final OrderModel order;
  final VoidCallback? onConfirm;

  static Future<void> show(
    BuildContext context, {
    required OrderModel order,
    VoidCallback? onConfirm,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
      ),
      builder: (_) =>
          SellerOrderDetailsSheet(order: order, onConfirm: onConfirm),
    );
  }

  void _copy(BuildContext context, String label, String value) {
    if (value.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: value.trim()));
    AppSnackBar.success(context, label, value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final needsAction =
        order.status == 'pending' || order.status == 'processing';
    final statusColor = switch (order.status) {
      'delivered' => palette.accent,
      'out_for_delivery' => AppColors.navyLight,
      'returned' => palette.error,
      _ => palette.brand,
    };

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.48,
      maxChildSize: 0.94,
      builder: (context, scroll) {
        return ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
          children: [
            Center(
              child: Container(
                width: 42.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2.h,
                    children: [
                      Text(
                        strings.bookingLabel,
                        style: AppTextStyles.caption(context),
                      ),
                      Text(
                        order.orderNumber,
                        style: AppTextStyles.authTitle(
                          context,
                        ).copyWith(fontSize: 22.sp),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  child: Text(
                    OrderModel.localizedStatus(order.status, strings.isArabic),
                    style: AppTextStyles.caption(context).copyWith(
                      color: statusColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 14.h),
            OrderProgressTrack(status: order.status),
            SizedBox(height: 16.h),
            _SectionCard(
              title: strings.customerLabel,
              children: [
                _InfoTile(
                  icon: SolarIconsBold.userRounded,
                  label: order.customerName,
                  sub: [
                    if (order.customerPhone.isNotEmpty)
                      strings.ltrPhone(order.customerPhone),
                    if ((order.customerEmail ?? '').isNotEmpty)
                      order.customerEmail!,
                  ].join(' • '),
                  trailing: order.customerPhone.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () => _copy(
                            context,
                            strings.phoneCopied,
                            order.customerPhone,
                          ),
                          icon: Icon(
                            SolarIconsOutline.copy,
                            size: 18.r,
                            color: palette.brand,
                          ),
                        ),
                ),
                _InfoTile(
                  icon: SolarIconsBold.mapPointWave,
                  label: '${order.governorate} - ${order.city}',
                  sub: order.address,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            if ((order.hubName ?? '').isNotEmpty ||
                (order.packageId ?? '').isNotEmpty ||
                (order.driverName ?? '').isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: _SectionCard(
                  title: strings.assignedHubLabel,
                  children: [
                    if ((order.hubName ?? '').isNotEmpty)
                      _InfoTile(
                        icon: SolarIconsBold.buildings,
                        label: order.hubName!,
                        sub: [
                          if ((order.hubCode ?? '').isNotEmpty) order.hubCode!,
                          if ((order.hubCity ?? '').isNotEmpty) order.hubCity!,
                          if ((order.packageId ?? '').isNotEmpty)
                            order.packageId!,
                        ].join(' • '),
                      ),
                    if ((order.driverName ?? '').isNotEmpty)
                      _InfoTile(
                        icon: SolarIconsBold.delivery,
                        label: strings.driverLabel(order.driverName!),
                        sub: [
                          if ((order.driverPhone ?? '').isNotEmpty)
                            strings.ltrPhone(order.driverPhone!),
                          if ((order.driverVehicle ?? '').isNotEmpty)
                            order.driverVehicle!,
                          if ((order.driverPlate ?? '').isNotEmpty)
                            order.driverPlate!,
                        ].join(' • '),
                      ),
                  ],
                ),
              ),
            _SectionCard(
              title: strings.orderDetails,
              children: [
                for (final item in order.items)
                  Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Row(
                      spacing: 10.w,
                      children: [
                        Container(
                          width: 46.r,
                          height: 46.r,
                          decoration: BoxDecoration(
                            color: palette.fieldFill,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: (item.imageUrl?.isNotEmpty ?? false)
                              ? ProductImage(url: item.imageUrl)
                              : Icon(
                                  SolarIconsOutline.box,
                                  color: palette.brand,
                                ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2.h,
                            children: [
                              Text(
                                item.productTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.fieldLabel(context),
                              ),
                              Text(
                                [
                                  if ((item.brandName ?? '').isNotEmpty)
                                    item.brandName!,
                                  if (item.size.isNotEmpty) item.size,
                                  if (item.color.isNotEmpty) item.color,
                                  '×${item.quantity}',
                                ].join(' • '),
                                style: AppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          strings.priceLabel(item.unitPrice * item.quantity),
                          style: AppTextStyles.fieldLabel(
                            context,
                          ).copyWith(color: palette.brand),
                        ),
                      ],
                    ),
                  ),
                Divider(color: palette.border, height: 14.h),
                _PriceRow(
                  label: strings.itemsSubtotalLabel,
                  value: strings.priceLabel(order.itemsTotal),
                ),
                _PriceRow(
                  label: strings.shippingFeeLabel,
                  value: strings.priceLabel(order.shippingFee),
                ),
                _PriceRow(
                  label: strings.paymentStatusLabel,
                  value:
                      '${order.paymentMethod.toUpperCase()} • ${order.paymentStatus}',
                ),
                _PriceRow(
                  label: strings.total,
                  value: strings.priceLabel(order.totalAmount),
                  emphasize: true,
                ),
              ],
            ),
            if (needsAction && onConfirm != null) ...[
              SizedBox(height: 16.h),
              AppButton(
                label: order.status == 'pending'
                    ? strings.confirmOrderTitle
                    : strings.markReadyCollection,
                onPressed: () {
                  Navigator.pop(context);
                  onConfirm!();
                },
                height: 50.h,
                radius: 14.r,
                backgroundColor: palette.brand,
                foregroundColor: palette.onBrand,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8.h,
        children: [
          Text(
            title,
            style: AppTextStyles.fieldLabel(
              context,
            ).copyWith(color: palette.brand, fontWeight: FontWeight.w800),
          ),
          ...children,
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.sub,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.w,
      children: [
        Icon(icon, size: 18.r, color: palette.accent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2.h,
            children: [
              Text(label, style: AppTextStyles.fieldLabel(context)),
              if (sub.isNotEmpty)
                Text(sub, style: AppTextStyles.cardDescription(context)),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: emphasize
                ? AppTextStyles.fieldLabel(context)
                : AppTextStyles.caption(context),
          ),
          Text(
            value,
            style: emphasize
                ? AppTextStyles.cardTitle(
                    context,
                  ).copyWith(fontSize: 16.sp, color: palette.brand)
                : AppTextStyles.fieldLabel(context),
          ),
        ],
      ),
    );
  }
}
