import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../home/shell/home_colors.dart';
import '../data/models/order_model.dart';
import '../data/repo/orders_repo.dart';

class CustomerOrdersPage extends StatefulWidget {
  const CustomerOrdersPage({super.key});

  @override
  State<CustomerOrdersPage> createState() => _CustomerOrdersPageState();
}

class _CustomerOrdersPageState extends State<CustomerOrdersPage> {
  final _trackController = TextEditingController();
  bool _loading = true;
  bool _tracking = false;
  Failure? _failure;
  List<OrderModel> _orders = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _trackController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final res = await getIt<OrdersRepo>().getMyOrders();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) => setState(() {
        _loading = false;
        _orders = list;
      }),
    );
  }

  Future<void> _trackOrder() async {
    final code = _trackController.text.trim();
    if (code.isEmpty || _tracking) return;
    FocusScope.of(context).unfocus();
    setState(() => _tracking = true);
    final res = await getIt<OrdersRepo>().getOrder(code);
    if (!mounted) return;
    setState(() => _tracking = false);
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (order) => _OrderDetailsSheet.show(context, order),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14.h,
                  children: [
                    Text(
                      strings.navOrders,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp),
                    ),
                    Row(
                      spacing: 10.w,
                      children: [
                        Expanded(
                          child: AppTextField(
                            controller: _trackController,
                            hint: strings.trackByNumber,
                            prefixIcon: SolarIconsOutline.magnifier,
                            textInputAction: TextInputAction.search,
                          ),
                        ),
                        SizedBox(
                          width: 96.w,
                          child: AppButton(
                            label: strings.isArabic ? 'تتبع' : 'Track',
                            isLoading: _tracking,
                            onPressed: _trackOrder,
                            height: 52.h,
                            radius: 16.r,
                            backgroundColor: palette.brand,
                            foregroundColor: palette.onBrand,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failure != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.r),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12.h,
                      children: [
                        Icon(
                          SolarIconsOutline.dangerCircle,
                          size: 48.r,
                          color: palette.error,
                        ),
                        Text(
                          FailureMessage.message(strings, _failure!),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.cardDescription(context),
                        ),
                        AppButton(
                          label: strings.retry,
                          width: 160.w,
                          height: 46.h,
                          onPressed: _load,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_orders.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24.r),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10.h,
                      children: [
                        Icon(
                          SolarIconsOutline.billList,
                          size: 56.r,
                          color: palette.textSecondary,
                        ),
                        Text(
                          strings.noOrdersYet,
                          style: AppTextStyles.cardTitle(context),
                        ),
                        Text(
                          strings.noOrdersSubtitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.cardDescription(context),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return _OrderCard(
                      order: order,
                      onTap: () => _OrderDetailsSheet.show(context, order),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final isDelivered = order.status == 'delivered';
    final statusColor = isDelivered ? palette.accent : palette.brand;

    return InkWell(
      borderRadius: BorderRadius.circular(20.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10.h,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.orderNumber,
                    style: AppTextStyles.cardTitle(
                      context,
                    ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    OrderModel.localizedStatus(order.status, strings.isArabic),
                    style: AppTextStyles.caption(context).copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            if (order.items.isNotEmpty)
              Text(
                order.items
                    .map((e) => '${e.productTitle} (×${e.quantity})')
                    .join(' • '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardDescription(context),
              ),
            if (!isDelivered && (order.otpCode?.isNotEmpty ?? false))
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: palette.accent.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      SolarIconsBold.shieldKeyhole,
                      size: 18.r,
                      color: palette.accent,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        strings.doorstepOtpLabel,
                        style: AppTextStyles.caption(
                          context,
                        ).copyWith(fontSize: 12.sp, color: palette.text),
                      ),
                    ),
                    Text(
                      order.otpCode!,
                      style: AppTextStyles.cardTitle(context).copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${order.governorate} • ${order.city}',
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
                Text(
                  strings.priceLabel(order.totalAmount),
                  style: AppTextStyles.cardTitle(context).copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: palette.brand,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderDetailsSheet extends StatelessWidget {
  final OrderModel order;

  const _OrderDetailsSheet({required this.order});

  static Future<void> show(BuildContext context, OrderModel order) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OrderDetailsSheet(order: order),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final currentIdx = OrderModel.pipeline.indexOf(order.status);

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 28.h),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16.h,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${strings.orderDetails} • ${order.orderNumber}',
                  style: AppTextStyles.cardTitle(context),
                ),
                Text(
                  strings.priceLabel(order.totalAmount),
                  style: AppTextStyles.cardTitle(
                    context,
                  ).copyWith(color: palette.brand),
                ),
              ],
            ),
            if (order.otpCode != null && order.otpCode!.isNotEmpty)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.doorstepOtpLabel,
                          style: AppTextStyles.fieldLabel(context),
                        ),
                        Text(
                          order.otpCode!,
                          style: AppTextStyles.cardTitle(
                            context,
                          ).copyWith(color: palette.accent, fontSize: 22.sp),
                        ),
                      ],
                    ),
                    Text(
                      strings.doorstepOtpHint,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            Text(
              strings.trackingTimeline,
              style: AppTextStyles.fieldLabel(context),
            ),
            Column(
              spacing: 8.h,
              children: [
                for (var i = 0; i < OrderModel.pipeline.length; i++)
                  Row(
                    children: [
                      Icon(
                        i <= currentIdx
                            ? SolarIconsBold.checkCircle
                            : SolarIconsOutline.clockCircle,
                        size: 20.r,
                        color: i <= currentIdx
                            ? palette.accent
                            : palette.textSecondary,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        OrderModel.localizedStatus(
                          OrderModel.pipeline[i],
                          strings.isArabic,
                        ),
                        style: AppTextStyles.fieldText(context).copyWith(
                          fontWeight: i == currentIdx
                              ? FontWeight.w700
                              : FontWeight.w400,
                          color: i <= currentIdx
                              ? palette.text
                              : palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (order.hubName != null || order.driverName != null)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6.h,
                  children: [
                    if (order.hubName != null)
                      Text(
                        '${order.hubName} (${order.hubCode ?? ''})',
                        style: AppTextStyles.fieldLabel(context),
                      ),
                    if (order.driverName != null)
                      Text(
                        '${order.driverName} • ${order.driverPhone ?? ''}',
                        style: AppTextStyles.caption(context),
                      ),
                    if (order.driverVehicle != null)
                      Text(
                        '${order.driverVehicle} • ${order.driverPlate ?? ''}',
                        style: AppTextStyles.caption(context),
                      ),
                  ],
                ),
              ),
            for (final item in order.items)
              Container(
                padding: EdgeInsets.all(12.r),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: palette.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2.h,
                        children: [
                          Text(
                            item.productTitle,
                            style: AppTextStyles.fieldLabel(context),
                          ),
                          Text(
                            '${item.size} • ${item.color} • ×${item.quantity}',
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
          ],
        ),
      ),
    );
  }
}
