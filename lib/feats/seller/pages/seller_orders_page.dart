import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_loader.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';

import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';
import '../data/logic/seller_orders_cubit.dart';
import '../data/logic/seller_orders_state.dart';
import '../data/repo/seller_repo.dart';
import 'widgets/seller_order_card.dart';
import 'widgets/seller_order_details_sheet.dart';

/// Seller orders screen backed by `GET /seller/orders` via [SellerOrdersCubit].
class SellerOrdersPage extends StatelessWidget {
  const SellerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SellerOrdersCubit>(
      create: (_) =>
          SellerOrdersCubit(getIt<SellerRepo>(), getIt<OrdersRepo>())..load(),
      child: const _SellerOrdersView(),
    );
  }
}

class _SellerOrdersView extends StatelessWidget {
  const _SellerOrdersView();

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    final filters = [
      (SellerOrderFilter.all, strings.filterAll),
      (SellerOrderFilter.pendingReview, strings.pendingReviewFilter),
      (SellerOrderFilter.readyForHub, strings.readyForHubFilter),
      (SellerOrderFilter.inHub, strings.inHubFilter),
      (SellerOrderFilter.inTransit, strings.filterTransit),
      (SellerOrderFilter.delivered, strings.filterDelivered),
    ];

    return BlocConsumer<SellerOrdersCubit, SellerOrdersState>(
      listenWhen: (prev, curr) =>
          curr.actionFailure != null || curr.updatedOrderNumber != null,
      listener: (context, state) {
        final cubit = context.read<SellerOrdersCubit>();
        final err = state.actionFailure;
        final updatedNum = state.updatedOrderNumber;
        cubit.clearEvents();

        if (err != null) {
          AppSnackBar.show(
            context,
            type: FailureMessage.snackType(err),
            title: FailureMessage.title(strings, err),
            message: FailureMessage.message(strings, err),
          );
        } else if (updatedNum != null) {
          AppSnackBar.success(
            context,
            updatedNum,
            OrderModel.localizedStatus(
              'ready_for_collection',
              strings.isArabic,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<SellerOrdersCubit>();
        final visible = state.filteredOrders;

        return SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: palette.brand,
            backgroundColor: palette.card,
            onRefresh: () => cubit.load(),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 14.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12.h,
                      children: [
                        Text(
                          strings.navOrders,
                          style: AppTextStyles.authTitle(
                            context,
                          ).copyWith(fontSize: 26.sp),
                        ),
                        if (!state.loading && state.orders.isNotEmpty)
                          Container(
                            padding: EdgeInsets.all(14.r),
                            decoration: BoxDecoration(
                              gradient: palette.primaryGradient,
                              borderRadius: BorderRadius.circular(18.r),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _MetricCol(
                                    label: strings.totalOrdersLabel,
                                    value: '${state.orders.length}',
                                  ),
                                ),
                                Expanded(
                                  child: _MetricCol(
                                    label: strings.needsConfirmationLabel,
                                    value: '${state.pendingReviewCount}',
                                  ),
                                ),
                                Expanded(
                                  child: _MetricCol(
                                    label: strings.grossSales,
                                    value: strings.priceLabel(
                                      state.totalRevenue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        SizedBox(
                          height: 36.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: filters.length,
                            separatorBuilder: (_, _) => SizedBox(width: 8.w),
                            itemBuilder: (context, i) {
                              final (f, label) = filters[i];
                              final active = state.filter == f;
                              final count = state.countFor(f);
                              return GestureDetector(
                                onTap: () => cubit.setFilter(f),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: active
                                        ? palette.brand
                                        : palette.fieldFill,
                                    borderRadius: BorderRadius.circular(18.r),
                                    border: Border.all(
                                      color: active
                                          ? palette.brand
                                          : palette.border,
                                    ),
                                  ),
                                  child: Text(
                                    '$label ($count)',
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: active
                                              ? palette.onBrand
                                              : palette.text,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (state.loading && state.orders.isEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                    sliver: const SliverToBoxAdapter(
                      child: OrdersListSkeleton(),
                    ),
                  )
                else if (state.failure != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 12.h,
                        children: [
                          Text(FailureMessage.message(strings, state.failure!)),
                          AppButton(
                            label: strings.retry,
                            width: 150.w,
                            height: 44.h,
                            onPressed: () => cubit.load(),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (visible.isEmpty)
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
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        final order = visible[index];
                        return SellerOrderCard(
                          order: order,
                          isUpdating: state.updatingOrderId == order.id,
                          onConfirm: () => cubit.confirmForHub(order),
                          onTap: () => SellerOrderDetailsSheet.show(
                            context,
                            order: order,
                            onConfirm: () => cubit.confirmForHub(order),
                          ),
                        );
                      },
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

class _MetricCol extends StatelessWidget {
  const _MetricCol({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2.h,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption(context).copyWith(
            fontSize: 11.sp,
            color: palette.onPrimary.withValues(alpha: 0.8),
          ),
        ),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.fieldLabel(context).copyWith(
            color: palette.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
