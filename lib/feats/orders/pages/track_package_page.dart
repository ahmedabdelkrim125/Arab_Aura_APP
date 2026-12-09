import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';

import '../../admin/data/repo/admin_repo.dart';
import '../../collector/data/repo/collector_repo.dart';
import '../../home/shell/home_colors.dart';
import '../../map/data/egypt_geo.dart';
import '../../map/data/geocoding_service.dart';
import '../../map/widgets/aura_map.dart';
import '../../map/widgets/map_chrome.dart';
import '../../map/widgets/map_markers.dart';
import '../../map/data/route_service.dart';
import '../../products/widgets/product_image.dart';
import '../data/logic/track_package_cubit.dart';
import '../data/logic/track_package_state.dart';
import '../data/models/order_model.dart';
import '../data/repo/orders_repo.dart';
import '../widgets/order_progress_track.dart';
import '../widgets/parcel_searching_overlay.dart';
import 'order_delivered_success_page.dart';

/// Uber-style "Track Package" live screen for customers backed by
/// [TrackPackageCubit].
class TrackPackagePage extends StatelessWidget {
  const TrackPackagePage({super.key, required this.initialOrder});

  final OrderModel initialOrder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TrackPackageCubit>(
      create: (_) => TrackPackageCubit(
        initialOrder: initialOrder,
        ordersRepo: getIt<OrdersRepo>(),
        collectorRepo: getIt<CollectorRepo>(),
        adminRepo: getIt<AdminRepo>(),
        routeService: getIt<RouteService>(),
        geocoder: getIt<GeocodingService>(),
      )..start(),
      child: const _TrackPackageView(),
    );
  }
}

class _TrackPackageView extends StatefulWidget {
  const _TrackPackageView();

  @override
  State<_TrackPackageView> createState() => _TrackPackageViewState();
}

class _TrackPackageViewState extends State<_TrackPackageView> {
  final MapController _map = MapController();
  bool _mapReady = false;
  bool _introScanning = true;
  Timer? _introTimer;

  @override
  void initState() {
    super.initState();
    _introTimer = Timer(const Duration(milliseconds: 2800), () {
      if (mounted) setState(() => _introScanning = false);
    });
  }

  @override
  void dispose() {
    _introTimer?.cancel();
    _map.dispose();
    super.dispose();
  }

  void _fitCamera(TrackPackageState state) {
    if (!_mapReady || !mounted) return;
    final pts = <LatLng>[
      ...?state.activeRoute?.points,
      ...state.traveledTrail,
      ?state.hubPoint,
      ?state.driverPoint,
      ?state.destination,
    ];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _map.move(pts.first, 14);
      return;
    }
    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(pts),
        padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 340.h),
        maxZoom: 16,
      ),
    );
  }

  void _copyPhone(String phone) {
    if (phone.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: phone.trim()));
    final strings = AppStrings.of(context);
    AppSnackBar.success(context, strings.phoneCopied, phone.trim());
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final routeColor = palette.isDark ? palette.accent : AppColors.navyLight;

    return BlocConsumer<TrackPackageCubit, TrackPackageState>(
      listenWhen: (prev, curr) =>
          curr.shouldFitCamera != prev.shouldFitCamera ||
          curr.shouldCelebrateDelivery != prev.shouldCelebrateDelivery,
      listener: (context, state) {
        final cubit = context.read<TrackPackageCubit>();
        if (state.shouldFitCamera) {
          cubit.acknowledgeCameraFit();
          _fitCamera(state);
        }
        if (state.shouldCelebrateDelivery) {
          cubit.acknowledgeCelebration();
          OrderDeliveredSuccessPage.show(
            context,
            order: state.order,
            isDriverView: false,
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<TrackPackageCubit>();
        final order = state.order;
        final initialCenter =
            state.driverPoint ??
            state.destination ??
            state.hubPoint ??
            EgyptGeo.defaultCenter;

        return Scaffold(
          backgroundColor: palette.background,
          body: Stack(
            children: [
              Positioned.fill(
                child: AuraMap(
                  controller: _map,
                  initialCenter: initialCenter,
                  initialZoom: 13,
                  onMapReady: () {
                    _mapReady = true;
                    _fitCamera(state);
                  },
                  layers: [
                    AuraTrailLayer(points: state.traveledTrail),
                    if (order.status != 'delivered')
                      AuraRouteLayer(
                        color: routeColor,
                        points: state.activeRoute?.points ?? const [],
                        approximate: state.activeRoute?.isApproximate ?? false,
                      ),
                    MarkerLayer(
                      markers: _markers(palette, strings, state, routeColor),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                    child: Row(
                      children: [
                        MapRoundButton(
                          icon: isRtl
                              ? Icons.arrow_forward_rounded
                              : Icons.arrow_back_rounded,
                          onTap: () => Navigator.of(context).pop(),
                        ),
                        const Spacer(),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 10.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(24.r),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.16),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            strings.trackPackageTitle,
                            style: AppTextStyles.fieldLabel(context).copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        MapRoundButton(
                          icon: Icons.refresh_rounded,
                          loading: state.refreshing,
                          onTap: () => cubit.pollLive(silent: false, fit: true),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                end: 16.w,
                bottom: MediaQuery.sizeOf(context).height * 0.50,
                child: Column(
                  spacing: 10.h,
                  children: [
                    MapRoundButton(
                      icon: Icons.zoom_out_map_rounded,
                      tooltip: strings.liveTracking,
                      onTap: () => _fitCamera(state),
                    ),
                    if (state.driverPoint != null)
                      MapRoundButton(
                        icon: Icons.local_shipping_rounded,
                        tooltip: strings.recenter,
                        onTap: () => _map.move(state.driverPoint!, 15),
                      ),
                  ],
                ),
              ),
              DraggableScrollableSheet(
                initialChildSize: 0.48,
                minChildSize: 0.34,
                maxChildSize: 0.86,
                builder: (context, scrollController) {
                  return Container(
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(28.r),
                      ),
                      border: Border(top: BorderSide(color: palette.border)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 24,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: ListView(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
                      children: [
                        Center(
                          child: Container(
                            width: 42.w,
                            height: 4.5.h,
                            margin: EdgeInsets.only(bottom: 16.h),
                            decoration: BoxDecoration(
                              color: palette.border,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                        _driverRow(context, palette, strings, order),
                        SizedBox(height: 14.h),
                        _statusBanner(context, palette, strings, state),
                        if (order.status != 'delivered' &&
                            (order.otpCode?.isNotEmpty ?? false)) ...[
                          SizedBox(height: 12.h),
                          _otpBanner(context, palette, strings, order),
                        ],
                        SizedBox(height: 14.h),
                        _bookingCard(context, palette, strings, state),
                        if (order.items.isNotEmpty) ...[
                          SizedBox(height: 16.h),
                          Text(
                            strings.orderDetails,
                            style: AppTextStyles.fieldLabel(context),
                          ),
                          SizedBox(height: 8.h),
                          for (final item in order.items) ...[
                            _itemTile(context, palette, strings, item),
                            SizedBox(height: 8.h),
                          ],
                        ],
                      ],
                    ),
                  );
                },
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeOut,
                  child: _introScanning
                      ? Stack(
                          key: const ValueKey<String>('intro-scanning'),
                          children: [
                            ParcelSearchingOverlay(
                              orderNumber: order.orderNumber,
                            ),
                          ],
                        )
                      : const SizedBox.shrink(
                          key: ValueKey<String>('intro-done'),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Marker> _markers(
    AppPalette palette,
    AppStrings strings,
    TrackPackageState state,
    Color routeColor,
  ) {
    final markers = <Marker>[];
    final order = state.order;
    if (state.hubPoint != null) {
      markers.add(
        Marker(
          point: state.hubPoint!,
          width: 46,
          height: 46,
          child: HubPin(color: palette.brand, selected: true),
        ),
      );
    }
    if (state.destination != null) {
      markers.add(
        Marker(
          point: state.destination!,
          width: 120,
          height: 82,
          alignment: Alignment.topCenter,
          child: DestinationPin(
            label: order.city,
            selected: true,
            color: palette.accent,
          ),
        ),
      );
    }

    final vehiclePoint = order.status == 'out_for_delivery'
        ? (state.driverPoint ?? state.hubPoint)
        : (order.status == 'delivered' ? null : state.hubPoint);

    if (vehiclePoint != null) {
      final etaMins = state.activeRoute?.etaMinutes;
      markers.add(
        Marker(
          point: vehiclePoint,
          width: 120,
          height: 120,
          child: LiveLocationMarker(
            headingDegrees: state.driverHeading,
            color: routeColor,
            etaLabel: etaMins == null ? null : strings.etaMinutes(etaMins),
          ),
        ),
      );
    }
    return markers;
  }

  Widget _driverRow(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    OrderModel order,
  ) {
    final name = (order.driverName ?? '').trim();
    final hasDriver = name.isNotEmpty;
    final initial = hasDriver ? name.characters.first : 'A';
    final phone = (order.driverPhone ?? '').trim();

    return Row(
      spacing: 12.w,
      children: [
        Container(
          width: 48.r,
          height: 48.r,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: palette.primaryGradient,
          ),
          child: hasDriver
              ? Text(
                  initial,
                  style: AppTextStyles.cardTitle(
                    context,
                  ).copyWith(color: Colors.white),
                )
              : Icon(
                  SolarIconsBold.delivery,
                  color: Colors.white,
                  size: 22.r,
                ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2.h,
            children: [
              Row(
                spacing: 6.w,
                children: [
                  Text(
                    strings.deliveryAgentLabel,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(color: palette.textSecondary),
                  ),
                  Icon(
                    Icons.star_rounded,
                    size: 15.r,
                    color: palette.accent,
                  ),
                  Text(
                    '4.9',
                    style: AppTextStyles.caption(context).copyWith(
                      fontWeight: FontWeight.w800,
                      color: palette.text,
                    ),
                  ),
                ],
              ),
              Text(
                hasDriver ? strings.driverLabel(name) : strings.waitingDriverAssign,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.cardTitle(
                  context,
                ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w800),
              ),
              if ((order.driverVehicle ?? '').isNotEmpty)
                Text(
                  '${order.driverVehicle}'
                  '${(order.driverPlate ?? '').isEmpty ? '' : ' • ${order.driverPlate}'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
            ],
          ),
        ),
        if (phone.isNotEmpty)
          _CircleActionBtn(
            icon: SolarIconsBold.phone,
            onTap: () => _copyPhone(phone),
          ),
        _CircleActionBtn(
          icon: SolarIconsBold.chatRoundDots,
          onTap: () {
            if (phone.isNotEmpty) {
              _copyPhone(phone);
            } else {
              AppSnackBar.info(
                context,
                order.orderNumber,
                OrderModel.localizedStatus(order.status, strings.isArabic),
              );
            }
          },
        ),
      ],
    );
  }

  Widget _statusBanner(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    TrackPackageState state,
  ) {
    final order = state.order;
    final isDelivered = order.status == 'delivered';
    final statusTitle = OrderModel.localizedStatus(
      order.status,
      strings.isArabic,
    );
    final eta = state.activeRoute?.etaMinutes;
    final km = state.activeRoute?.distanceKm;
    final syncSecs = state.lastSyncAt == null
        ? null
        : DateTime.now().difference(state.lastSyncAt!).inSeconds;
    final dotColor = isDelivered ? palette.accent : palette.brand;

    return InkWell(
      borderRadius: BorderRadius.circular(14.r),
      onTap: isDelivered
          ? () => OrderDeliveredSuccessPage.show(
              context,
              order: order,
              isDriverView: false,
            )
          : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: isDelivered
              ? palette.accent.withValues(alpha: 0.12)
              : palette.fieldFill,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isDelivered
                ? palette.accent.withValues(alpha: 0.35)
                : palette.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4.h,
          children: [
            Row(
              children: [
                Container(
                  width: 8.r,
                  height: 8.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dotColor,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    isDelivered
                        ? strings.deliveredSuccessBanner
                        : eta != null
                        ? '$statusTitle • ${strings.arrivingInMinutes(eta)}'
                        : statusTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700),
                  ),
                ),
                if (isDelivered)
                  Text(
                    strings.tapToCelebrateDelivery,
                    style: AppTextStyles.caption(context).copyWith(
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else if (km != null)
                  Text(
                    strings.kmLeftLabel(km),
                    style: AppTextStyles.caption(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: palette.textSecondary,
                    ),
                  ),
              ],
            ),
            if (syncSecs != null)
              Text(
                '${strings.liveTracking} • ${strings.updatedAgo(syncSecs)}',
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 11.sp, color: palette.textSecondary),
              ),
          ],
        ),
      ),
    );
  }

  Widget _otpBanner(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    OrderModel order,
  ) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: palette.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(
            SolarIconsBold.shieldKeyhole,
            color: palette.accent,
            size: 24.r,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.h,
              children: [
                Text(
                  strings.doorstepOtpLabel,
                  style: AppTextStyles.fieldLabel(context),
                ),
                Text(
                  strings.doorstepOtpHint,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            order.otpCode!,
            style: AppTextStyles.authTitle(
              context,
            ).copyWith(fontSize: 22.sp, color: palette.accent),
          ),
        ],
      ),
    );
  }

  Widget _bookingCard(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    TrackPackageState state,
  ) {
    final order = state.order;
    final isDelivered = order.status == 'delivered';
    final isTransit = order.status == 'out_for_delivery';
    final badgeColor = isDelivered
        ? palette.accent
        : isTransit
        ? AppColors.navyLight
        : palette.brand;
    final eta = state.activeRoute?.etaMinutes;
    final fromPlace = (order.hubName?.isNotEmpty ?? false)
        ? order.hubName!
        : (strings.isArabic ? 'مركز التجميع' : 'Micro-Hub');

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14.h,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2.h,
                  children: [
                    Text(
                      strings.bookingLabel,
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(color: palette.textSecondary),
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
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Text(
                  OrderModel.localizedStatus(order.status, strings.isArabic),
                  style: AppTextStyles.caption(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          OrderProgressTrack(
            status: order.status,
            etaText: !isDelivered && eta != null
                ? strings.awayMinutes(eta)
                : null,
          ),
          Row(
            children: [
              Expanded(
                child: _GridCell(
                  label: strings.fromLabel,
                  value: fromPlace,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _GridCell(
                  label: strings.toLabel,
                  value: '${order.city}, ${order.governorate}',
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _GridCell(
                  label: strings.orderCostLabel,
                  value:
                      '${strings.priceLabel(order.totalAmount)} (${order.paymentMethod.toUpperCase()})',
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _GridCell(
                  label: strings.customerLabel,
                  value: order.customerName,
                ),
              ),
            ],
          ),
          if (order.address.isNotEmpty)
            Text(
              order.address,
              style: AppTextStyles.caption(
                context,
              ).copyWith(color: palette.textSecondary),
            ),
        ],
      ),
    );
  }

  Widget _itemTile(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    OrderLineItem item,
  ) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: palette.fieldFill,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        spacing: 10.w,
        children: [
          Container(
            width: 44.r,
            height: 44.r,
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(10.r),
            ),
            clipBehavior: Clip.antiAlias,
            child: (item.imageUrl?.isNotEmpty ?? false)
                ? ProductImage(url: item.imageUrl)
                : Icon(SolarIconsOutline.box, size: 22.r, color: palette.brand),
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
    );
  }
}

class _CircleActionBtn extends StatelessWidget {
  const _CircleActionBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.brand,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42.r,
          height: 42.r,
          child: Icon(icon, size: 19.r, color: palette.onBrand),
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({required this.label, required this.value});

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
          style: AppTextStyles.caption(
            context,
          ).copyWith(fontSize: 11.sp, color: palette.textSecondary),
        ),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.fieldLabel(
            context,
          ).copyWith(fontSize: 13.sp, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
