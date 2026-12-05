import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';
import '../data/models/driver_models.dart';
import '../data/repo/driver_repo.dart';

class DriverDeliveriesPage extends StatefulWidget {
  const DriverDeliveriesPage({super.key});

  @override
  State<DriverDeliveriesPage> createState() => _DriverDeliveriesPageState();
}

class _DriverDeliveriesPageState extends State<DriverDeliveriesPage> {
  bool _loading = true;
  Failure? _failure;
  DriverMetrics? _metrics;
  List<OrderModel> _deliveries = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final repo = getIt<DriverRepo>();
    final delRes = await repo.getDeliveries();
    final metRes = await repo.getMetrics();
    if (!mounted) return;
    delRes.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) => setState(() {
        _loading = false;
        _deliveries = list;
        _metrics = metRes.fold((_) => null, (m) => m);
      }),
    );
  }

  Future<void> _startDelivery(OrderModel order) async {
    final res = await getIt<OrdersRepo>().updateOrderStatus(
      order.lookupId,
      status: 'out_for_delivery',
    );
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) {
        AppSnackBar.success(
          context,
          order.orderNumber,
          OrderModel.localizedStatus('out_for_delivery', strings.isArabic),
        );
        _load();
      },
    );
  }

  Future<void> _verifyOtp(OrderModel order) async {
    final otpCtrl = TextEditingController();
    final strings = AppStrings.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${strings.verifyDoorstepOtp} • ${order.orderNumber}'),
        content: AppTextField(
          controller: otpCtrl,
          hint: '4-digit OTP',
          keyboardType: TextInputType.number,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, otpCtrl.text.trim()),
            child: Text(strings.verifyCodeButton),
          ),
        ],
      ),
    );
    if (code == null || code.isEmpty || !mounted) return;
    final res = await getIt<OrdersRepo>().verifyOrderOtp(order.lookupId, code);
    if (!mounted) return;
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) {
        AppSnackBar.success(context, order.orderNumber, msg);
        _load();
      },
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
                      strings.navDeliveries,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp),
                    ),
                    if (_metrics != null)
                      Row(
                        spacing: 10.w,
                        children: [
                          _StatChip(
                            label: strings.earnedFees,
                            value: strings.priceLabel(
                              _metrics!.earnedDeliveryFees,
                            ),
                          ),
                          _StatChip(
                            label: strings.successRate,
                            value: _metrics!.successRate,
                          ),
                          _StatChip(label: '★', value: _metrics!.rating),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12.h,
                    children: [
                      Text(FailureMessage.message(strings, _failure!)),
                      AppButton(
                        label: strings.retry,
                        width: 150.w,
                        height: 44.h,
                        onPressed: _load,
                      ),
                    ],
                  ),
                ),
              )
            else if (_deliveries.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    strings.noOrdersYet,
                    style: AppTextStyles.cardDescription(context),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _deliveries.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final d = _deliveries[index];
                    final isDelivered = d.status == 'delivered';
                    final canStart = d.status == 'collected_in_hub';
                    return Container(
                      padding: EdgeInsets.all(16.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8.h,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${d.orderNumber} • ${d.packageId ?? ''}',
                                style: AppTextStyles.cardTitle(
                                  context,
                                ).copyWith(fontSize: 15.sp),
                              ),
                              Text(
                                OrderModel.localizedStatus(
                                  d.status,
                                  strings.isArabic,
                                ),
                                style: AppTextStyles.caption(context).copyWith(
                                  color: palette.brand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${d.customerName} (${d.customerPhone})',
                            style: AppTextStyles.fieldLabel(context),
                          ),
                          Text(
                            '${d.governorate} - ${d.city}\n${d.address}',
                            style: AppTextStyles.cardDescription(context),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${strings.priceLabel(d.totalAmount)} (${d.paymentMethod.toUpperCase()})',
                                style: AppTextStyles.fieldLabel(
                                  context,
                                ).copyWith(color: palette.brand),
                              ),
                              if (!isDelivered)
                                SizedBox(
                                  width: 170.w,
                                  child: AppButton(
                                    label: canStart
                                        ? strings.startDelivery
                                        : strings.verifyDoorstepOtp,
                                    onPressed: canStart
                                        ? () => _startDelivery(d)
                                        : () => _verifyOtp(d),
                                    height: 42.h,
                                    radius: 12.r,
                                    backgroundColor: canStart
                                        ? palette.brand
                                        : palette.accent,
                                    foregroundColor: palette.onPrimary,
                                    textStyle: AppTextStyles.caption(
                                      context,
                                    ).copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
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

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: palette.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2.h,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(context).copyWith(fontSize: 11.sp),
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.fieldLabel(
                context,
              ).copyWith(color: palette.brand),
            ),
          ],
        ),
      ),
    );
  }
}
