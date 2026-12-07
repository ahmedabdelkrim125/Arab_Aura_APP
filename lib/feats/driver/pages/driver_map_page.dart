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
import '../data/logic/driver_tracking_controller.dart';
import '../data/repo/driver_repo.dart';
import '../widgets/delivery_actions.dart';
import '../widgets/delivery_steps.dart';

/// Uber-style live map for couriers: own GPS position (pushed to the API while
/// online), the active deliveries as drop-off pins and a route to the selected
/// one with ETA and distance.
class DriverMapPage extends StatefulWidget {
  const DriverMapPage({super.key});

  @override
  State<DriverMapPage> createState() => _DriverMapPageState();
}

class _DriverMapPageState extends State<DriverMapPage>
    with WidgetsBindingObserver {
  static const double _rerouteMeters = 150;

  late final DriverTrackingController _tracking = DriverTrackingController(
    repo: getIt<DriverRepo>(),
  );
  final MapController _map = MapController();
  final RouteService _routes = getIt<RouteService>();
  final GeocodingService _geocoder = getIt<GeocodingService>();
  final Set<String> _precise = {};
  int _loadGen = 0;

  bool _mapReady = false;
  bool _centeredOnDriver = false;
  bool _loading = true;
  bool _acting = false;
  bool _syncWarned = false;
  Failure? _failure;

  List<OrderModel> _deliveries = const [];
  final Map<String, LatLng> _destinations = {};
  String? _selectedId;

  static const double _maxRouteMeters = 250000;

  bool _tooFar = false;
  final Set<String> _arrived = {};
  Timer? _ticker;
  RouteInfo? _route;
  LatLng? _routeFrom;
  String? _routeFor;
  bool _routing = false;

  OrderModel? get _selected {
    for (final d in _deliveries) {
      if (d.lookupId == _selectedId) return d;
    }
    return _deliveries.isEmpty ? null : _deliveries.first;
  }

  LatLng? get _selectedDestination {
    final s = _selected;
    return s == null ? null : _destinations[s.lookupId];
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tracking.addListener(_onTracking);
    _tracking.initLocation();
    _loadDeliveries();
    // Keeps the "updated 12s ago" label fresh while online.
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _tracking.isOnline) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _tracking
      ..removeListener(_onTracking)
      ..dispose();
    _map.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Coming back from the system settings screen: re-check without prompting.
    if (state == AppLifecycleState.resumed &&
        _tracking.access != LocationAccess.granted) {
      _tracking.initLocation(request: false);
    }
  }

  void _onTracking() {
    if (!mounted) return;
    final here = _tracking.position;

    if (here != null && _mapReady && !_centeredOnDriver) {
      _centeredOnDriver = true;
      _map.move(here, 15);
    }

    if (_tracking.lastSyncFailed && !_syncWarned) {
      _syncWarned = true;
      final strings = AppStrings.of(context);
      AppSnackBar.show(
        context,
        type: SnackType.warning,
        title: strings.liveTracking,
        message: strings.locationSyncFailed,
      );
    } else if (!_tracking.lastSyncFailed) {
      _syncWarned = false;
    }

    _detectArrival();
    setState(() {});
    _refreshRoute();
  }

  /// Marks the selected delivery as arrived once the courier is within ~120 m
  /// of an *exact* drop-off point. Approximate (city-centre) destinations can't
  /// be used for this, so there the courier taps "I've arrived".
  void _detectArrival() {
    final order = _selected;
    final here = _tracking.position;
    final exact = order?.destinationLocation;
    if (order == null || here == null || exact == null) return;
    if (order.status != 'out_for_delivery') return;
    if (_arrived.contains(order.lookupId)) return;
    if (const Distance().as(LengthUnit.Meter, here, exact) <= 120) {
      _arrived.add(order.lookupId);
    }
  }

  Future<void> _loadDeliveries() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final res = await getIt<DriverRepo>().getDeliveries();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) {
        final active = list
            .where((o) => o.status != 'delivered' && o.status != 'returned')
            .toList();
        _destinations.clear();
        for (final o in active) {
          final point =
              o.destinationLocation ??
              EgyptGeo.spread(
                seed: '${o.lookupId}|${o.address}',
                governorate: o.governorate,
                city: o.city,
              );
          if (point != null) _destinations[o.lookupId] = point;
        }
        setState(() {
          _loading = false;
          _deliveries = active;
          if (_selectedId == null ||
              !active.any((o) => o.lookupId == _selectedId)) {
            _selectedId = active.isEmpty ? null : active.first.lookupId;
          }
          _route = null;
          _routeFor = null;
          _arrived.removeWhere((id) => !active.any((o) => o.lookupId == id));
        });
        _refreshRoute(fit: true);
        _geocodeAll(active, ++_loadGen);
      },
    );
  }

  /// Replaces the instant city-centre placeholder of each drop-off with a
  /// geocoded address (selected delivery first), then re-routes if needed.
  Future<void> _geocodeAll(List<OrderModel> orders, int gen) async {
    final ordered = [...orders]
      ..sort((a, b) {
        if (a.lookupId == _selected?.lookupId) return -1;
        if (b.lookupId == _selected?.lookupId) return 1;
        return 0;
      });
    for (final o in ordered) {
      if (o.destinationLocation != null) continue;
      final r = await _geocoder.geocode(
        address: o.address,
        city: o.city,
        governorate: o.governorate,
      );
      if (!mounted || gen != _loadGen) return;
      if (r == null) continue;
      setState(() {
        _destinations[o.lookupId] = r.point;
        if (r.precise) _precise.add(o.lookupId);
      });
      if (o.lookupId == _selected?.lookupId) {
        _route = null;
        _routeFor = null;
        _refreshRoute(fit: true);
      }
    }
  }

  Future<void> _refreshRoute({bool fit = false}) async {
    final from = _tracking.position;
    final selected = _selected;
    final to = _selectedDestination;
    if (from == null || selected == null || to == null || _routing) return;

    final sameTarget = _routeFor == selected.lookupId;
    final prev = _routeFrom;
    final moved = prev == null
        ? double.infinity
        : const Distance().as(LengthUnit.Meter, prev, from);
    if (sameTarget && _route != null && moved < _rerouteMeters && !fit) return;

    // A GPS fix hundreds of km away (e.g. an emulator parked in California)
    // can't produce a meaningful delivery route.
    if (const Distance().as(LengthUnit.Meter, from, to) > _maxRouteMeters) {
      setState(() {
        _tooFar = true;
        _route = null;
        _routeFrom = from;
        _routeFor = selected.lookupId;
      });
      return;
    }

    _routing = true;
    final route = await _routes.route(from, to);
    _routing = false;
    if (!mounted) return;
    setState(() {
      _tooFar = false;
      _route = route;
      _routeFrom = from;
      _routeFor = selected.lookupId;
    });
    if (fit || !sameTarget) _fitRoute();
  }

  void _fitRoute() {
    if (!_mapReady) return;
    final points = <LatLng>[
      ...?_route?.points,
      ?_tracking.position,
      ?_selectedDestination,
    ];
    if (points.length < 2) {
      final only = points.isEmpty ? null : points.first;
      if (only != null) _map.move(only, 14);
      return;
    }
    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 300.h),
        maxZoom: 16,
      ),
    );
  }

  void _select(OrderModel order) {
    if (order.lookupId == _selectedId) return;
    setState(() {
      _selectedId = order.lookupId;
      _route = null;
      _routeFor = null;
      _tooFar = false;
    });
    final to = _destinations[order.lookupId];
    if (_tracking.position == null && to != null && _mapReady) {
      _map.move(to, 14);
    }
    _refreshRoute(fit: true);
  }

  void _recenter() {
    final here = _tracking.position;
    if (here == null) {
      _tracking.initLocation();
      return;
    }
    _map.move(here, 16);
  }

  Future<void> _toggleOnline(bool online) async {
    if (online) {
      await _tracking.goOnline();
    } else {
      await _tracking.goOffline();
    }
  }

  Future<void> _runAction(Future<bool> Function() action) async {
    if (_acting) return;
    setState(() => _acting = true);
    final ok = await action();
    if (!mounted) return;
    setState(() => _acting = false);
    if (ok) _loadDeliveries();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final here = _tracking.position;
    final initialCenter =
        here ?? _selectedDestination ?? EgyptGeo.defaultCenter;

    return Stack(
      fit: StackFit.expand,
      children: [
        AuraMap(
          controller: _map,
          initialCenter: initialCenter,
          initialZoom: here == null ? 11 : 15,
          onMapReady: () {
            _mapReady = true;
            final p = _tracking.position;
            if (p != null && !_centeredOnDriver) {
              _centeredOnDriver = true;
              _map.move(p, 15);
            }
          },
          layers: [
            // Where the courier has already been (grey-blue), then the route
            // still to go (accent colour), like delivery-tracking apps.
            AuraTrailLayer(points: _tracking.trail),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10.h,
                children: [
                  MapStatusPill(
                    label: _tracking.isOnline
                        ? strings.youAreOnline
                        : strings.youAreOffline,
                    active: _tracking.isOnline,
                    trailing: Switch(
                      value: _tracking.isOnline,
                      onChanged: _tracking.busy ? null : _toggleOnline,
                    ),
                  ),
                  if (_tracking.accessChecked &&
                      _tracking.access != LocationAccess.granted)
                    LocationAccessBanner(
                      access: _tracking.access,
                      onRetry: _tracking.initLocation,
                      onOpenSettings: () {
                        final service = const LocationService();
                        _tracking.access == LocationAccess.serviceDisabled
                            ? service.openLocationSettings()
                            : service.openAppSettings();
                      },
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
                child: MapRoundButton(
                  icon: SolarIconsOutline.mapPoint,
                  tooltip: strings.recenter,
                  onTap: _recenter,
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
    final selected = _selected;
    for (final order in _deliveries) {
      final point = _destinations[order.lookupId];
      if (point == null) continue;
      final isSelected = order.lookupId == selected?.lookupId;
      markers.add(
        Marker(
          point: point,
          width: 120,
          height: isSelected ? 82 : 38,
          alignment: Alignment.topCenter,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _select(order),
            child: DestinationPin(
              label: order.orderNumber,
              selected: isSelected,
              color: isSelected ? palette.brand : palette.textSecondary,
            ),
          ),
        ),
      );
    }
    final here = _tracking.position;
    if (here != null) {
      markers.add(
        Marker(
          point: here,
          width: 120,
          height: 120,
          child: LiveLocationMarker(
            headingDegrees: _tracking.heading,
            color: palette.accent,
            etaLabel: _route == null
                ? null
                : AppStrings.of(context).etaMinutes(_route!.etaMinutes),
          ),
        ),
      );
    }
    return markers;
  }

  Widget _panel(BuildContext context, AppPalette palette, AppStrings strings) {
    if (_loading) {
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
            onPressed: _loadDeliveries,
            height: 46.h,
            radius: 14.r,
          ),
        ],
      );
    }

    final order = _selected;
    if (order == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 18.h),
        child: Row(
          spacing: 14.w,
          children: [
            Icon(
              SolarIconsOutline.delivery,
              size: 32.r,
              color: palette.textSecondary,
            ),
            Expanded(
              child: Text(
                strings.noActiveDeliveries,
                style: AppTextStyles.fieldLabel(context),
              ),
            ),
            IconButton(
              onPressed: _loadDeliveries,
              icon: Icon(SolarIconsOutline.mapPoint, color: palette.brand),
            ),
          ],
        ),
      );
    }

    final route = _route;
    final canStart = order.status == 'collected_in_hub';
    final arrived = _arrived.contains(order.lookupId);
    final stage = deliveryStageFor(order.status, arrived: arrived);
    final approximate =
        order.destinationLocation == null &&
        !_precise.contains(order.lookupId) &&
        _destinations.containsKey(order.lookupId);

    final String actionLabel;
    final VoidCallback actionTap;
    final Color actionBg;
    final Color actionFg;
    if (canStart) {
      actionLabel = strings.startDelivery;
      actionBg = auraInk(context);
      actionFg = auraInk(context).computeLuminance() > 0.5
          ? Colors.black
          : Colors.white;
      actionTap = () => _runAction(() async {
        final ok = await DeliveryActions.startDelivery(context, order);
        // Starting a delivery implies the courier must be visible: go online.
        if (ok && !_tracking.isOnline) _tracking.goOnline();
        return ok;
      });
    } else if (stage == DeliveryStage.onTheWay) {
      actionLabel = strings.iHaveArrived;
      actionBg = auraInk(context);
      actionFg = auraInk(context).computeLuminance() > 0.5
          ? Colors.black
          : Colors.white;
      actionTap = () => setState(() => _arrived.add(order.lookupId));
    } else {
      actionLabel = strings.verifyDoorstepOtp;
      actionBg = palette.accent;
      actionFg = palette.onPrimary;
      actionTap = () =>
          _runAction(() => DeliveryActions.verifyOtp(context, order));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                route == null
                    ? '--'
                    : '${strings.etaMinutes(route.etaMinutes)} • '
                          '${strings.distanceKm(route.distanceKm)}',
                style: AppTextStyles.authTitle(context)
                    .copyWith(fontSize: 24.sp),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: palette.brand.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                OrderModel.localizedStatus(order.status, strings.isArabic),
                style: AppTextStyles.caption(
                  context,
                ).copyWith(color: palette.brand, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (_tooFar)
          Text(
            strings.farFromDestination,
            style: AppTextStyles.caption(context),
          ),
        if (route?.isApproximate ?? false)
          Text(strings.routeUnavailable, style: AppTextStyles.caption(context)),
        _trackingRow(context, palette, strings),
        DeliverySteps(stage: stage),
        if (stage == DeliveryStage.arrived)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              strings.arrivedHint,
              style: AppTextStyles.caption(context)
                  .copyWith(color: palette.text, fontWeight: FontWeight.w600),
            ),
          ),
        if (_deliveries.length > 1)
          SizedBox(
            height: 36.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _deliveries.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (context, i) {
                final d = _deliveries[i];
                final on = d.lookupId == order.lookupId;
                return GestureDetector(
                  onTap: () => _select(d),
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
                      d.orderNumber,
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
                color: palette.brand.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                SolarIconsBold.mapPointWave,
                color: palette.brand,
                size: 20.r,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2.h,
                children: [
                  Text(
                    '${order.customerName} • ${order.customerPhone}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.fieldLabel(context),
                  ),
                  Text(
                    '${order.governorate} - ${order.city}\n${order.address}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.cardDescription(context),
                  ),
                  if (approximate)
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
        AppButton(
          label: actionLabel,
          isLoading: _acting,
          onPressed: actionTap,
          height: 54.h,
          radius: 16.r,
          backgroundColor: actionBg,
          foregroundColor: actionFg,
        ),
      ],
    );
  }

  /// "Live tracking on • updated 4s ago" / "Tracking paused" with a quick
  /// action to go online.
  Widget _trackingRow(
    BuildContext context,
    AppPalette palette,
    AppStrings strings,
  ) {
    final online = _tracking.isOnline;
    final last = _tracking.lastSyncAt;
    final String text;
    if (!online) {
      text = strings.trackingPaused;
    } else if (_tracking.lastSyncFailed) {
      text = strings.locationSyncFailed;
    } else if (last == null) {
      text = strings.trackingLive;
    } else {
      final secs = DateTime.now().difference(last).inSeconds;
      text = '${strings.trackingLive} • ${strings.updatedAgo(secs)}';
    }
    final color = online && !_tracking.lastSyncFailed
        ? palette.accent
        : palette.textSecondary;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        spacing: 8.w,
        children: [
          Container(
            width: 8.r,
            height: 8.r,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(context)
                  .copyWith(color: palette.text, fontWeight: FontWeight.w600),
            ),
          ),
          if (!online)
            GestureDetector(
              onTap: _tracking.busy ? null : _tracking.goOnline,
              child: Text(
                strings.goOnline,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(color: palette.brand, fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ),
    );
  }
}
