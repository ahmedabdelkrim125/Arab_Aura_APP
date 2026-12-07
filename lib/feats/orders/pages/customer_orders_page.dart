import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_loader.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';

import '../../home/shell/home_colors.dart';
import '../data/logic/customer_orders_cubit.dart';
import '../data/logic/customer_orders_state.dart';
import '../data/models/order_model.dart';
import '../data/repo/orders_repo.dart';
import '../widgets/parcel_searching_overlay.dart';
import '../widgets/shipping_order_card.dart';
import 'track_package_page.dart';

class CustomerOrdersPage extends StatelessWidget {
  const CustomerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CustomerOrdersCubit>(
      create: (_) => CustomerOrdersCubit(getIt<OrdersRepo>())..load(),
      child: const _CustomerOrdersView(),
    );
  }
}

class _CustomerOrdersView extends StatefulWidget {
  const _CustomerOrdersView();

  @override
  State<_CustomerOrdersView> createState() => _CustomerOrdersViewState();
}

class _CustomerOrdersViewState extends State<_CustomerOrdersView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openTrack(OrderModel order) async {
    final cubit = context.read<CustomerOrdersCubit>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TrackPackagePage(initialOrder: order),
      ),
    );
    if (mounted) cubit.load(silent: true);
  }

  Future<void> _showQuickTrackDialog() async {
    final ctrl = TextEditingController();
    final strings = AppStrings.of(context);
    final cubit = context.read<CustomerOrdersCubit>();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.trackByNumber),
        content: AppTextField(
          controller: ctrl,
          hint: 'ORD-9824',
          prefixIcon: SolarIconsOutline.magnifier,
          textInputAction: TextInputAction.search,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: Text(strings.isArabic ? 'تتبع' : 'Track'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (code != null && code.isNotEmpty && mounted) {
      FocusScope.of(context).unfocus();
      await cubit.trackByCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return BlocConsumer<CustomerOrdersCubit, CustomerOrdersState>(
      listenWhen: (prev, curr) =>
          curr.trackedOrder != null || curr.searchFailure != null,
      listener: (context, state) {
        final cubit = context.read<CustomerOrdersCubit>();
        final tracked = state.trackedOrder;
        final err = state.searchFailure;
        cubit.clearOneShotEvents();

        if (err != null) {
          AppSnackBar.show(
            context,
            type: FailureMessage.snackType(err),
            title: FailureMessage.title(strings, err),
            message: FailureMessage.message(strings, err),
          );
        } else if (tracked != null) {
          _openTrack(tracked);
        }
      },
      builder: (context, state) {
        final cubit = context.read<CustomerOrdersCubit>();
        final visible = state.filteredOrders;

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.24, 0.25],
                  colors: [
                    palette.brand.withValues(alpha: palette.isDark ? 0.14 : 0.08),
                    palette.background,
                    palette.background,
                  ],
                ),
              ),
              child: SafeArea(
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
                          padding: EdgeInsets.fromLTRB(20.w, 18.h, 20.w, 12.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 14.h,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      strings.myShippingTitle,
                                      style: AppTextStyles.authTitle(
                                        context,
                                      ).copyWith(fontSize: 25.sp),
                                    ),
                                  ),
                                  Material(
                                    color: palette.card,
                                    shape: const CircleBorder(),
                                    elevation: 1,
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: _showQuickTrackDialog,
                                      child: Container(
                                        width: 44.r,
                                        height: 44.r,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: palette.border,
                                          ),
                                        ),
                                        child: Icon(
                                          SolarIconsOutline.mapPointWave,
                                          size: 20.r,
                                          color: palette.brand,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              _SearchParcelBar(
                                controller: _searchController,
                                hint: strings.searchParcelHint,
                                onChanged: cubit.setQuery,
                                onSubmitted: (v) {
                                  FocusScope.of(context).unfocus();
                                  cubit.trackByCode(v);
                                },
                                onClear: () {
                                  _searchController.clear();
                                  cubit.setQuery('');
                                },
                              ),
                              SizedBox(
                                height: 40.h,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    _FilterChipPill(
                                      label: strings.filterAll,
                                      count: state.countFor(ShippingFilter.all),
                                      selected:
                                          state.filter == ShippingFilter.all,
                                      onTap: () =>
                                          cubit.setFilter(ShippingFilter.all),
                                    ),
                                    SizedBox(width: 8.w),
                                    _FilterChipPill(
                                      label: strings.filterTransit,
                                      count:
                                          state.countFor(ShippingFilter.transit),
                                      selected:
                                          state.filter == ShippingFilter.transit,
                                      onTap: () => cubit.setFilter(
                                        ShippingFilter.transit,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    _FilterChipPill(
                                      label: strings.filterOnProcess,
                                      count:
                                          state.countFor(ShippingFilter.process),
                                      selected:
                                          state.filter == ShippingFilter.process,
                                      onTap: () => cubit.setFilter(
                                        ShippingFilter.process,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    _FilterChipPill(
                                      label: strings.filterDelivered,
                                      count: state.countFor(
                                        ShippingFilter.delivered,
                                      ),
                                      selected: state.filter ==
                                          ShippingFilter.delivered,
                                      onTap: () => cubit.setFilter(
                                        ShippingFilter.delivered,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.loading)
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(20.w, 6.h, 20.w, 28.h),
                          sliver: const SliverToBoxAdapter(
                            child: OrdersListSkeleton(),
                          ),
                        )
                      else if (state.failure != null)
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
                                    FailureMessage.message(
                                      strings,
                                      state.failure!,
                                    ),
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.cardDescription(
                                      context,
                                    ),
                                  ),
                                  AppButton(
                                    label: strings.retry,
                                    width: 160.w,
                                    height: 46.h,
                                    onPressed: () => cubit.load(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else if (visible.isEmpty)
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
                                    style: AppTextStyles.cardDescription(
                                      context,
                                    ),
                                  ),
                                  if (state.query.trim().isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 8.h),
                                      child: AppButton(
                                        label: strings.isArabic
                                            ? 'تتبع "${state.query}" من الخادم'
                                            : 'Track "${state.query}" online',
                                        width: 220.w,
                                        height: 46.h,
                                        onPressed: () {
                                          FocusScope.of(context).unfocus();
                                          cubit.trackByCode(state.query);
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 28.h),
                          sliver: SliverList.separated(
                            itemCount: visible.length,
                            separatorBuilder: (_, _) => SizedBox(height: 14.h),
                            itemBuilder: (context, index) {
                              final order = visible[index];
                              return ShippingOrderCard(
                                order: order,
                                onTap: () => _openTrack(order),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (state.searchingParcel) const ParcelSearchingOverlay(),
          ],
        );
      },
    );
  }
}

class _SearchParcelBar extends StatelessWidget {
  const _SearchParcelBar({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      height: 52.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(28.r),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.18 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        spacing: 10.w,
        children: [
          Icon(
            SolarIconsOutline.magnifier,
            size: 20.r,
            color: palette.textSecondary,
          ),
          Expanded(
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: AppTextStyles.fieldText(context),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTextStyles.fieldHint(context),
                border: InputBorder.none,
                isCollapsed: true,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close_rounded,
                size: 18.r,
                color: palette.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: selected ? palette.brand : palette.card,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: selected ? palette.brand : palette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6.w,
          children: [
            Text(
              label,
              style: AppTextStyles.caption(context).copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: selected ? palette.onBrand : palette.text,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: selected
                    ? palette.onBrand.withValues(alpha: 0.18)
                    : palette.fieldFill,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '$count',
                style: AppTextStyles.caption(context).copyWith(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  color: selected ? palette.onBrand : palette.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
