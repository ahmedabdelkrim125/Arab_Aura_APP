import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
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

import '../../home/shell/home_colors.dart';
import '../../map/data/egypt_geo.dart';
import '../../map/data/geocoding_service.dart';
import '../../map/data/location_service.dart';
import '../../map/data/route_service.dart';
import '../../map/widgets/aura_map.dart';
import '../../map/widgets/map_chrome.dart';
import '../../map/widgets/map_markers.dart';
import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';
import '../data/models/hub_models.dart';
import '../data/repo/collector_repo.dart';

/// Uber-style map for hub collectors: micro-hubs, the orders waiting in /
/// leaving the hubs, the collector's own position and, for orders that are out
/// for delivery, the driver's live position (when the API exposes it).
class CollectorMapPage extends StatefulWidget {
  const CollectorMapPage({super.key});

  @override
  State<CollectorMapPage> createState() => _CollectorMapPageState();
}

class _CollectorMapPageState extends State<CollectorMapPage> {
  static const Duration _pollEvery = Duration(seconds: 15);
  static const int _maxPolledOrders = 8;

  final MapController _map = MapController();
  final RouteService _routes = getIt<RouteService>();
  final GeocodingService _geocoder = getIt<GeocodingService>();
  int _loadGen = 0;
  final LocationService _location = const LocationService();

  bool _mapReady = false;
  bool _loading = true;
  Failure? _failure;

  List<MicroHub> _hubs = const [];
  List<OrderModel> _orders = const [];
  final Map<String, LatLng> _hubPoints = {};
  final Map<String, LatLng> _orderPoints = {};
  final Map<String, LatLng> _driverPoints = {};

  LatLng? _me;
  MicroHub? _hub;
  OrderModel? _order;
  List<HubPackage> _packages = const [];
  bool _loadingPackages = false;

  RouteInfo? _route;
  int _routeToken = 0;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _locate(request: true, move: false);
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate({required bool request, required bool move}) async {
    final access = await _location.ensureAccess(request: request);
    if (!mounted) return;
    if (access != LocationAccess.granted) {
      if (move) {
        final strings = AppStrings.of(context);
        AppSnackBar.show(
          context,
          type: SnackType.warning,
          title: strings.locationDeniedTitle,
          message: strings.locationDeniedBody,
        );
      }
      return;
    }
    final fix = await _location.current();
    if (!mounted || fix == null) return;
    setState(() => _me = LocationService.toLatLng(fix));
    if (move && _mapReady) _map.move(_me!, 15);
    if (_hub != null) _routeTo(_me, _hubPoints[_hub!.code]);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final repo = getIt<CollectorRepo>();
    final hubsFuture = repo.getHubs();
    final ordersFuture = repo.getCollectorOrders();
    final hubsRes = await hubsFuture;
    final ordersRes = await ordersFuture;
    if (!mounted) return;

    hubsRes.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (hubs) {
        final orders = ordersRes.fold(
          (_) => const <OrderModel>[],
          (list) => list,
        );
        _hubPoints.clear();
        _orderPoints.clear();
        for (final hub in hubs) {
          final p =
              hub.location ??
              EgyptGeo.lookup(governorate: hub.governorate, city: hub.city);
          if (p != null) _hubPoints[hub.code] = p;
        }
        for (final o in orders) {
          final p =
              o.destinationLocation ??
              EgyptGeo.spread(
                seed: '${o.lookupId}|${o.address}',
                governorate: o.governorate,
                city: o.city,
              );
          if (p != null) _orderPoints[o.lookupId] = p;
        }
        setState(() {
          _loading = false;
          _hubs = hubs.where((h) => h.active).toList();
          _orders = orders;
          _order = null;
          _route = null;
          if (_hub == null || !_hubs.any((h) => h.code == _hub!.code)) {
            _hub = _nearestHub() ?? (_hubs.isEmpty ? null : _hubs.first);
          }
        });
        if (_hub != null) _loadPackages(_hub!);
        _startPolling();
        _geocodeOrders(_orders, ++_loadGen);
        WidgetsBinding.instance.addPostFrameCallback((_) => _fitAll());
      },
    );
  }

  /// Refines each order's placeholder (city centre) with a geocoded address.
  Future<void> _geocodeOrders(List<OrderModel> orders, int gen) async {
    for (final o in orders.take(15)) {
      if (o.destinationLocation != null) continue;
      final r = await _geocoder.geocode(
        address: o.address,
        city: o.city,
        governorate: o.governorate,
      );
      if (!mounted || gen != _loadGen) return;
      if (r != null) setState(() => _orderPoints[o.lookupId] = r.point);
    }
  }

  MicroHub? _nearestHub() {
    final me = _me;
    if (me == null) return null;
    MicroHub? best;
    var bestMeters = double.infinity;
    for (final hub in _hubs) {
      final p = _hubPoints[hub.code];
      if (p == null) continue;
      final m = const Distance().as(LengthUnit.Meter, me, p);
      if (m < bestMeters) {
        bestMeters = m;
        best = hub;
      }
    }
    return best;
  }

  Future<void> _loadPackages(MicroHub hub) async {
    setState(() {
      _loadingPackages = true;
      _packages = const [];
    });
    final res = await getIt<CollectorRepo>().getHubPackages(hub.code);
    if (!mounted || _hub?.code != hub.code) return;
    setState(() {
      _loadingPackages = false;
      _packages = res.fold((_) => const <HubPackage>[], (list) => list);
    });
  }

  void _startPolling() {
    _poll?.cancel();
    final hasTransit = _orders.any((o) => o.status == 'out_for_delivery');
    if (!hasTransit) return;
    _pollDrivers();
    _poll = Timer.periodic(_pollEvery, (_) => _pollDrivers());
  }

  Future<void> _pollDrivers() async {
    final repo = getIt<OrdersRepo>();
    final inTransit = _orders
        .where((o) => o.status == 'out_for_delivery')
        .take(_maxPolledOrders)
        .toList();
    for (final o in inTransit) {
      final res = await repo.getOrder(o.lookupId);
      if (!mounted) return;
      res.fold((_) {}, (fresh) {
        final p = fresh.driverLocation;
        if (p != null) setState(() => _driverPoints[o.lookupId] = p);
      });
    }
    if (_order != null) _routeForOrder(_order!);
  }

  Future<void> _routeTo(LatLng? from, LatLng? to) async {
    if (from == null || to == null) {
      if (mounted) setState(() => _route = null);
      return;
    }
    if (const Distance().as(LengthUnit.Meter, from, to) > 250000) {
      ++_routeToken;
      if (mounted) setState(() => _route = null);
      return;
    }
    final token = ++_routeToken;
    final route = await _routes.route(from, to);
    if (!mounted || token != _routeToken) return;
    setState(() => _route = route);
  }

  void _routeForOrder(OrderModel order) {
    _routeTo(_driverPoints[order.lookupId], _orderPoints[order.lookupId]);
  }

  void _selectHub(MicroHub hub) {
    setState(() {
      _hub = hub;
      _order = null;
      _route = null;
    });
    final p = _hubPoints[hub.code];
    if (p != null && _mapReady) _map.move(p, 14);
    _loadPackages(hub);
    _routeTo(_me, p);
  }

  void _selectOrder(OrderModel order) {
    setState(() {
      _order = order;
      _route = null;
    });
    final dest = _orderPoints[order.lookupId];
    final driver = _driverPoints[order.lookupId];
    if (_mapReady) {
      final pts = [?driver, ?dest];
      if (pts.length >= 2) {
        _map.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(pts),
            padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 300.h),
            maxZoom: 16,
          ),
        );
      } else if (pts.isNotEmpty) {
        _map.move(pts.first, 14);
      }
    }
    _routeForOrder(order);
  }

  void _fitAll() {
    if (!_mapReady) return;
    final pts = <LatLng>[
      ..._hubPoints.values,
      ..._orderPoints.values,
      ..._driverPoints.values,
      ?_me,
    ];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _map.move(pts.first, 13);
      return;
    }
    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(pts),
        padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 300.h),
        maxZoom: 15,
      ),
    );
  }

  Color _statusColor(AppPalette palette, String status) {
    return switch (status) {
      'out_for_delivery' => palette.brand,
      'collected_in_hub' || 'ready_for_collection' => palette.accent,
      _ => palette.textSecondary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final inTransit = _orders
        .where((o) => o.status == 'out_for_delivery')
        .length;

    return Stack(
      fit: StackFit.expand,
      children: [
        AuraMap(
          controller: _map,
          initialCenter: _me ?? EgyptGeo.defaultCenter,
          initialZoom: 10,
          onMapReady: () {
            _mapReady = true;
            _fitAll();
          },
          layers: [
            AuraRouteLayer(
              color: palette.accent,
              points: _route?.points ?? const [],
              approximate: _route?.isApproximate ?? false,
            ),
            MarkerLayer(markers: _markers(palette)),
          ],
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
                  MapStatusPill(
                    label: strings.activeDeliveriesCount(inTransit),
                    active: inTransit > 0,
                  ),
                  const Spacer(),
                  MapRoundButton(
                    icon: Icons.refresh_rounded,
                    tooltip: strings.retry,
                    loading: _loading,
                    onTap: _load,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
                child: Column(
                  spacing: 10.h,
                  children: [
                    MapRoundButton(
                      icon: Icons.zoom_out_map_rounded,
                      tooltip: strings.liveTracking,
                      onTap: _fitAll,
                    ),
                    MapRoundButton(
                      icon: SolarIconsBold.mapPointWave,
                      tooltip: strings.recenter,
                      onTap: () => _locate(request: true, move: true),
                    ),
                  ],
                ),
              ),
              MapBottomPanel(child: _panel(context, palette, strings)),
            ],
          ),
        ),
      ],
    );
  }

  List<Marker> _markers(AppPalette palette) {
    final markers = <Marker>[];

    for (final order in _orders) {
      final p = _orderPoints[order.lookupId];
      if (p == null) continue;
      final selected = _order?.lookupId == order.lookupId;
      markers.add(
        Marker(
          point: p,
          width: 120,
          height: selected ? 82 : 38,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _selectOrder(order),
            child: DestinationPin(
              label: order.orderNumber,
              selected: selected,
              color: _statusColor(palette, order.status),
            ),
          ),
        ),
      );
    }

    for (final hub in _hubs) {
      final p = _hubPoints[hub.code];
      if (p == null) continue;
      final selected = _hub?.code == hub.code && _order == null;
      markers.add(
        Marker(
          point: p,
          width: 56,
          height: 56,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _selectHub(hub),
            child: HubPin(color: palette.accent, selected: selected),
          ),
        ),
      );
    }

    for (final entry in _driverPoints.entries) {
      final order = _orders.where((o) => o.lookupId == entry.key).firstOrNull;
      final selected = _order?.lookupId == entry.key;
      markers.add(
        Marker(
          point: entry.value,
          width: 120,
          height: 70,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: order == null ? null : () => _selectOrder(order),
            child: DriverPin(label: order?.driverName, selected: selected),
          ),
        ),
      );
    }

    final me = _me;
    if (me != null) {
      markers.add(
        Marker(
          point: me,
          width: 120,
          height: 120,
          child: LiveLocationMarker(color: palette.accent),
        ),
      );
    }
    return markers;
  }

  Widget _panel(BuildContext context, AppPalette palette, AppStrings strings) {
    if (_loading && _hubs.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 28.h),
        child: Center(child: CircularProgressIndicator(color: palette.brand)),
      );
    }
    if (_failure != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.h,
        children: [
          Text(
            FailureMessage.message(strings, _failure!),
            style: AppTextStyles.cardDescription(context),
          ),
          AppButton(
            label: strings.retry,
            onPressed: _load,
            height: 46.h,
            radius: 14.r,
          ),
        ],
      );
    }
    final order = _order;
    if (order != null) return _orderPanel(context, palette, strings, order);
    final hub = _hub;
    if (hub != null) return _hubPanel(context, palette, strings, hub);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: Text(
        strings.noOrdersYet,
        style: AppTextStyles.fieldLabel(context),
      ),
    );
  }

  Widget _etaText(BuildContext context, AppStrings strings) {
    final r = _route;
    return Text(
      r == null
          ? '--'
          : '${strings.etaMinutes(r.etaMinutes)} • ${strings.distanceKm(r.distanceKm)}',
      style: AppTextStyles.authTitle(context).copyWith(fontSize: 22.sp),
    );
  }

  Widget _hubPanel(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    MicroHub hub,
  ) {
    final isNearest = _me != null && _nearestHub()?.code == hub.code;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Row(
          children: [
            Expanded(child: _etaText(context, strings)),
            if (isNearest)
              _Badge(label: strings.nearestHub, color: palette.accent),
          ],
        ),
        if (_hubs.length > 1)
          SizedBox(
            height: 36.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _hubs.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (context, i) {
                final h = _hubs[i];
                final on = h.code == hub.code;
                return GestureDetector(
                  onTap: () => _selectHub(h),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? palette.brand : palette.fieldFill,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: on ? palette.brand : palette.border,
                      ),
                    ),
                    child: Text(
                      h.code,
                      style: AppTextStyles.caption(context).copyWith(
                        fontWeight: FontWeight.w700,
                        color: on ? palette.onBrand : palette.text,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.w,
          children: [
            Container(
              width: 38.r,
              height: 38.r,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                SolarIconsBold.buildings,
                color: palette.accent,
                size: 20.r,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2.h,
                children: [
                  Text(
                    hub.label(strings.isArabic),
                    style: AppTextStyles.fieldLabel(context),
                  ),
                  Text(
                    '${hub.code} • ${hub.city}, ${hub.governorate}',
                    style: AppTextStyles.caption(context),
                  ),
                  if (hub.address.isNotEmpty)
                    Text(
                      hub.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardDescription(context),
                    ),
                  if (hub.location == null)
                    Text(
                      strings.approxLocation,
                      style: AppTextStyles.caption(context)
                          .copyWith(color: palette.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        ),
        Text(
          '${strings.packagesInHub}${_loadingPackages ? '' : ' (${_packages.length})'}',
          style: AppTextStyles.fieldLabel(context),
        ),
        if (_loadingPackages)
          const LinearProgressIndicator(minHeight: 3)
        else if (_packages.isEmpty)
          Text(
            strings.noOrdersYet,
            style: AppTextStyles.cardDescription(context),
          )
        else
          for (final pkg in _packages.take(3))
            Row(
              spacing: 10.w,
              children: [
                Icon(
                  SolarIconsOutline.box,
                  size: 18.r,
                  color: palette.textSecondary,
                ),
                Expanded(
                  child: Text(
                    '${pkg.packageId} • ${pkg.status}'
                    '${pkg.driverName.isEmpty ? '' : ' • ${pkg.driverName}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardDescription(context),
                  ),
                ),
                Text(
                  '${pkg.ordersCount}',
                  style: AppTextStyles.fieldLabel(context),
                ),
              ],
            ),
      ],
    );
  }

  Widget _orderPanel(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
    OrderModel order,
  ) {
    final transit = order.status == 'out_for_delivery';
    final hasDriverPoint = _driverPoints.containsKey(order.lookupId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Row(
          children: [
            Expanded(
              child: transit && hasDriverPoint
                  ? _etaText(context, strings)
                  : Text(
                      order.orderNumber,
                      style: AppTextStyles.authTitle(context)
                          .copyWith(fontSize: 22.sp),
                    ),
            ),
            _Badge(
              label: OrderModel.localizedStatus(order.status, strings.isArabic),
              color: _statusColor(palette, order.status),
            ),
          ],
        ),
        Text(
          '${order.customerName}\n${order.governorate} - ${order.city}\n${order.address}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardDescription(context),
        ),
        if (order.destinationLocation == null)
          Text(
            strings.approxLocation,
            style: AppTextStyles.caption(context)
                .copyWith(color: palette.textSecondary),
          ),
        if ((order.driverName ?? '').isNotEmpty)
          Row(
            spacing: 10.w,
            children: [
              Icon(SolarIconsBold.delivery, size: 20.r, color: palette.brand),
              Expanded(
                child: Text(
                  '${strings.driverLabel(order.driverName!)}'
                  '${(order.driverPhone ?? '').isEmpty ? '' : ' • ${order.driverPhone}'}',
                  style: AppTextStyles.fieldLabel(context),
                ),
              ),
            ],
          ),
        if (transit && !hasDriverPoint)
          Text(
            strings.driverLocationPending,
            style: AppTextStyles.caption(context)
                .copyWith(color: palette.textSecondary),
          ),
        if ((order.packageId ?? '').isNotEmpty)
          Text(
            '${strings.hubPackages}: ${order.packageId}',
            style: AppTextStyles.caption(context),
          ),
        AppButton(
          label: strings.backToHub,
          variant: AppButtonVariant.outlined,
          onPressed: () {
            final h = _hub ?? (_hubs.isEmpty ? null : _hubs.first);
            if (h != null) _selectHub(h);
          },
          height: 46.h,
          radius: 14.r,
        ),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption(context)
            .copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
