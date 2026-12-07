import 'package:flutter/material.dart';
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

import '../../collector/data/repo/collector_repo.dart';
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';

class SellerOrdersPage extends StatefulWidget {
  const SellerOrdersPage({super.key});

  @override
  State<SellerOrdersPage> createState() => _SellerOrdersPageState();
}

class _SellerOrdersPageState extends State<SellerOrdersPage> {
  bool _loading = true;
  Failure? _failure;
  List<OrderModel> _orders = const [];
  String? _updatingId;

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
    // Use collector/hub orders if available (seller role has access or fallback to my-orders)
    var res = await getIt<CollectorRepo>().getCollectorOrders();
    final isSuccess = res.fold((_) => false, (_) => true);
    if (!isSuccess) {
      res = await getIt<OrdersRepo>().getMyOrders();
    }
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

  Future<void> _updateStatus(OrderModel order, String nextStatus) async {
    setState(() => _updatingId = order.id);
    final res = await getIt<OrdersRepo>().updateOrderStatus(
      order.lookupId,
      status: nextStatus,
    );
    if (!mounted) return;
    setState(() => _updatingId = null);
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
          OrderModel.localizedStatus(nextStatus, strings.isArabic),
        );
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
                child: Text(
                  strings.navOrders,
                  style: AppTextStyles.authTitle(context)
                      .copyWith(fontSize: 26.sp),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
                child: _ManualStatusCard(onUpdated: _load),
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
            else if (_orders.isEmpty)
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
                  itemCount: _orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final o = _orders[index];
                    final next = switch (o.status) {
                      'pending' => 'processing',
                      'processing' => 'ready_for_collection',
                      _ => null,
                    };
                    final nextLabel = switch (next) {
                      'processing' => strings.startProcessing,
                      'ready_for_collection' => strings.markReadyCollection,
                      _ => null,
                    };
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
                                o.orderNumber,
                                style: AppTextStyles.cardTitle(context)
                                    .copyWith(fontSize: 16.sp),
                              ),
                              Text(
                                OrderModel.localizedStatus(
                                  o.status,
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
                            '${o.customerName} • ${o.city}',
                            style: AppTextStyles.cardDescription(context),
                          ),
                          if (next == null)
                            Text(
                              switch (o.status) {
                                'ready_for_collection' =>
                                  strings.sellerHintReady,
                                'collected_in_hub' => strings.sellerHintInHub,
                                'out_for_delivery' => strings.sellerHintTransit,
                                'delivered' => strings.sellerHintDelivered,
                                _ => '',
                              },
                              style: AppTextStyles.caption(context)
                                  .copyWith(color: palette.accent),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                strings.priceLabel(o.totalAmount),
                                style: AppTextStyles.fieldLabel(context)
                                    .copyWith(color: palette.brand),
                              ),
                              if (next != null && nextLabel != null)
                                SizedBox(
                                  width: 170.w,
                                  child: AppButton(
                                    label: nextLabel,
                                    isLoading: _updatingId == o.id,
                                    onPressed: () => _updateStatus(o, next),
                                    height: 40.h,
                                    radius: 12.r,
                                    backgroundColor: palette.brand,
                                    foregroundColor: palette.onBrand,
                                    textStyle: AppTextStyles.caption(context)
                                        .copyWith(fontWeight: FontWeight.w700),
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

/// Lets the seller move an order forward by typing its number. The mobile API
/// has no "list my customers' orders" endpoint, so a freshly placed order may
/// not appear in the list above; this is the way to still process it.
class _ManualStatusCard extends StatefulWidget {
  const _ManualStatusCard({required this.onUpdated});

  final VoidCallback onUpdated;

  @override
  State<_ManualStatusCard> createState() => _ManualStatusCardState();
}

class _ManualStatusCardState extends State<_ManualStatusCard> {
  final _controller = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply(String status) async {
    final id = _controller.text.trim();
    if (id.isEmpty || _busy) return;
    setState(() => _busy = true);
    final res = await getIt<OrdersRepo>().updateOrderStatus(id, status: status);
    if (!mounted) return;
    setState(() => _busy = false);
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
          id,
          OrderModel.localizedStatus(status, strings.isArabic),
        );
        _controller.clear();
        widget.onUpdated();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          Text(
            strings.manualUpdateTitle,
            style: AppTextStyles.fieldLabel(context),
          ),
          Text(strings.manualUpdateHelp, style: AppTextStyles.caption(context)),
          AppTextField(controller: _controller, hint: strings.orderNumberField),
          Row(
            spacing: 10.w,
            children: [
              Expanded(
                child: AppButton(
                  label: strings.startProcessing,
                  isLoading: _busy,
                  onPressed: () => _apply('processing'),
                  height: 42.h,
                  radius: 12.r,
                  backgroundColor: palette.fieldFill,
                  foregroundColor: palette.text,
                ),
              ),
              Expanded(
                child: AppButton(
                  label: strings.markReadyCollection,
                  isLoading: _busy,
                  onPressed: () => _apply('ready_for_collection'),
                  height: 42.h,
                  radius: 12.r,
                  backgroundColor: palette.brand,
                  foregroundColor: palette.onBrand,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
