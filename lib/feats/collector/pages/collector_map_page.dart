import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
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

import '../../admin/data/repo/admin_repo.dart';
import '../../home/shell/home_colors.dart';
import '../../map/data/egypt_geo.dart';
import '../../map/data/geocoding_service.dart';
import '../../map/data/live_driver_cache.dart';
import '../../map/data/location_service.dart';
import '../../map/data/route_service.dart';
import '../../map/widgets/aura_map.dart';
import '../../map/widgets/map_chrome.dart';
import '../../map/widgets/map_markers.dart';
import '../../orders/data/models/order_model.dart';
import '../../orders/data/repo/orders_repo.dart';
import '../data/models/hub_models.dart';
import '../data/repo/collector_repo.dart';

/// Uber-style live map for hub collectors: micro-hubs, active hub orders,
/// collector's own GPS, and live driver tracking for out-for-delivery parcels.
class CollectorMapPage extends StatefulWidget {
  const CollectorMapPage({super.key});

  @override
  State<CollectorMapPage> createState() => _CollectorMapPageState();
}

class _CollectorMapPageState extends State<CollectorMapPage> {
  static const Duration _pollEvery = Duration(seconds: 8);
  static const int _maxPolledOrders = 8;

  final MapController _map = MapController();
  final RouteService _routes = getIt<RouteService>();
  final GeocodingService _geocoder = getIt<GeocodingService>();
  int _loadGen = 0;
  final LocationService _location = const LocationService();

  bool _mapReady = false;
  bool _loading = true;
  bool _acting = false;
  bool _canQueryAdminUsers = true;
  Failure? _failure;

  List<MicroHub> _hubs = const [];
  List<OrderModel> _orders = const [];
  final Map<String, LatLng> _hubPoints = {};
  final Map<String, LatLng> _orderPoints = {};
  final Map<String, LatLng> _driverPoints = {};
  final Map<String, double?> _driverHeadings = {};

  LatLng? _me;
  MicroHub? _hub;
  OrderModel? _order;
  List<HubPackage> _packages = const [];
  bool _loadingPackages = false;

  RouteInfo? _route;
  List<LatLng> _traveledTrail = const [];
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
    if (_hub != null && _order == null) _routeTo(_me, _hubPoints[_hub!.code]);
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
        _syncPoints(hubs, orders);
        setState(() {
          _loading = false;
          _hubs = hubs.where((h) => h.active).toList();
          _orders = orders;
          if (_order != null) {
            _order = orders
                .where((o) => o.lookupId == _order!.lookupId)
                .firstOrNull;
          }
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

  void _syncPoints(List<MicroHub> hubs, List<OrderModel> orders) {
    _hubPoints.clear();
    for (final hub in hubs) {
      final p =
          hub.location ??
          EgyptGeo.lookup(governorate: hub.governorate, city: hub.city);
      if (p != null) _hubPoints[hub.code] = p;
    }
    for (final o in orders) {
      if (o.destinationLocation != null) {
        _orderPoints[o.lookupId] = o.destinationLocation!;
      } else {
        _orderPoints.putIfAbsent(
          o.lookupId,
          () =>
              EgyptGeo.spread(
                seed: '${o.lookupId}|${o.address}',
                governorate: o.governorate,
                city: o.city,
              ) ??
              EgyptGeo.defaultCenter,
        );
      }
      if (o.driverLocation != null) {
        _driverPoints[o.lookupId] = o.driverLocation!;
      }
    }
  }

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
    _pollDrivers();
    _poll = Timer.periodic(_pollEvery, (_) => _pollDrivers());
  }

  Future<void> _pollDrivers() async {
    final ordersRes = await getIt<CollectorRepo>().getCollectorOrders();
    if (!mounted) return;
    ordersRes.fold((_) {}, (freshOrders) {
      _syncPoints(_hubs, freshOrders);
      setState(() {
        _orders = freshOrders;
        if (_order != null) {
          _order = freshOrders
              .where((o) => o.lookupId == _order!.lookupId)
              .firstOrNull;
        }
      });
    });

    // When running in Admin Role-Play mode, /admin/users exposes the driver's
    // live currentLat/currentLng directly from MongoDB.
    final adminDriverCoords = <String, LatLng>{};
    if (_canQueryAdminUsers) {
      final usersRes = await getIt<AdminRepo>().getUsers();
      if (!mounted) return;
      usersRes.fold((_) => _canQueryAdminUsers = false, (users) {
        for (final u in users) {
          if (u.role == 'driver' &&
              u.currentLat != null &&
              u.currentLng != null &&
              u.currentLat != 0 &&
              u.currentLng != 0) {
            adminDriverCoords[u.id] = LatLng(u.currentLat!, u.currentLng!);
            if (u.name.trim().isNotEmpty) {
              adminDriverCoords[u.name.trim().toLowerCase()] = LatLng(
                u.currentLat!,
                u.currentLng!,
              );
            }
          }
        }
      });
    }

    final repo = getIt<OrdersRepo>();
    final inTransit = _orders
        .where((o) => o.status == 'out_for_delivery')
        .take(_maxPolledOrders)
        .toList();
    for (final o in inTransit) {
      final res = await repo.getOrder(o.lookupId);
      if (!mounted) return;
      LatLng? p = res.fold((_) => null, (fresh) => fresh.driverLocation);
      p ??= o.driverId != null ? adminDriverCoords[o.driverId!] : null;
      p ??= (o.driverName != null && o.driverName!.trim().isNotEmpty)
          ? adminDriverCoords[o.driverName!.trim().toLowerCase()]
          : null;
      double? heading;
      if (p == null) {
        final cached = await LiveDriverCache.read(
          driverId: o.driverId,
          driverName: o.driverName,
        );
        if (cached != null) {
          p = cached.point;
          heading = cached.heading;
        }
      }
      if (!mounted) return;
      if (p != null) {
        setState(() {
          _driverPoints[o.lookupId] = p!;
          if (heading != null) _driverHeadings[o.lookupId] = heading;
        });
      }
    }
    if (_order != null) _routeForOrder(_order!);
  }

  Future<void> _routeTo(LatLng? from, LatLng? to, {LatLng? hubOrigin}) async {
    if (from == null || to == null) {
      if (mounted) {
        setState(() {
          _route = null;
          _traveledTrail = const [];
        });
      }
      return;
    }
    if (const Distance().as(LengthUnit.Meter, from, to) > 250000) {
      ++_routeToken;
      if (mounted) {
        setState(() {
          _route = null;
          _traveledTrail = const [];
        });
      }
      return;
    }
    final token = ++_routeToken;
    final route = await _routes.route(from, to);
    List<LatLng> trail = const [];
    if (hubOrigin != null &&
        const Distance().as(LengthUnit.Meter, hubOrigin, from) > 40 &&
        const Distance().as(LengthUnit.Meter, hubOrigin, from) <= 250000) {
      final covered = await _routes.route(hubOrigin, from);
      trail = covered.points;
    }
    if (!mounted || token != _routeToken) return;
    setState(() {
      _route = route;
      _traveledTrail = trail;
    });
  }

  void _routeForOrder(OrderModel order) {
    final dest = _orderPoints[order.lookupId];
    final driver = _driverPoints[order.lookupId];
    final hubOrigin =
        order.hubLocation ??
        (order.hubCode != null ? _hubPoints[order.hubCode!] : null) ??
        (_hub != null ? _hubPoints[_hub!.code] : null);

    if (driver != null) {
      _routeTo(driver, dest, hubOrigin: hubOrigin);
    } else if (hubOrigin != null) {
      _routeTo(hubOrigin, dest);
    }
  }

  void _selectHub(MicroHub hub) {
    setState(() {
      _hub = hub;
      _order = null;
      _route = null;
      _traveledTrail = const [];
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
      _traveledTrail = const [];
    });
    final dest = _orderPoints[order.lookupId];
    final driver = _driverPoints[order.lookupId];
    final hubOrigin =
        order.hubLocation ??
        (order.hubCode != null ? _hubPoints[order.hubCode!] : null);
    if (_mapReady) {
      final pts = [?driver, ?hubOrigin, ?dest];
      if (pts.length >= 2) {
        _map.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(pts),
            padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 320.h),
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
      if (_me != null &&
          _me!.latitude >= 21.5 &&
          _me!.latitude <= 32.5 &&
          _me!.longitude >= 24.5 &&
          _me!.longitude <= 37.5)
        _me!,
    ];
    if (pts.isEmpty) return;
    if (pts.length == 1) {
      _map.move(pts.first, 13);
      return;
    }
    _map.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(pts),
        padding: EdgeInsets.fromLTRB(48.w, 120.h, 48.w, 320.h),
        maxZoom: 15,
      ),
    );
  }

  Color _statusColor(AppPalette palette, String status) {
    return switch (status) {
      'out_for_delivery' => AppColors.orange,
      'collected_in_hub' || 'ready_for_collection' => palette.accent,
      _ => palette.textSecondary,
    };
  }

  void _copyPhone(String phone) {
    if (phone.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: phone.trim()));
    final strings = AppStrings.of(context);
    AppSnackBar.success(context, strings.phoneCopied, phone.trim());
  }

  Future<List<String>> _driverNames() async {
    final seen = <String>{};
    if (_canQueryAdminUsers) {
      final res = await getIt<AdminRepo>().getUsers();
      res.fold((_) => _canQueryAdminUsers = false, (users) {
        for (final u in users) {
          if (u.role == 'driver' && u.name.trim().isNotEmpty) {
            seen.add(u.name.trim());
          }
        }
      });
    }
    for (final o in _orders) {
      final dn = o.driverName?.trim() ?? '';
      if (dn.isNotEmpty) seen.add(dn);
    }
    return seen.toList();
  }

  Future<void> _consolidateOrder(OrderModel order) async {
    if (_acting) return;
    final pkgId = 'PKG-OCT-${1000 + Random().nextInt(8999)}';
    setState(() => _acting = true);
    final res = await getIt<CollectorRepo>().consolidate(
      packageId: pkgId,
      orderIds: [order.lookupId],
    );
    if (!mounted) return;
    setState(() => _acting = false);
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) async {
        AppSnackBar.success(context, pkgId, msg);
        await _pollDrivers();
        if (_hub != null) _loadPackages(_hub!);
      },
    );
  }

  Future<void> _assignDriverForOrder(OrderModel order) async {
    if (_acting) return;
    final pkgId = (order.packageId ?? '').trim().isNotEmpty
        ? order.packageId!.trim()
        : 'PKG-OCT-9001';
    final pkgCtrl = TextEditingController(text: pkgId);
    final names = await _driverNames();
    if (!mounted) return;
    final initialDriver = (order.driverName ?? '').trim().isNotEmpty
        ? order.driverName!.trim()
        : (names.isNotEmpty ? names.first : '');
    final drvCtrl = TextEditingController(text: initialDriver);
    final strings = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(strings.assignDriver),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10.h,
            children: [
              AppTextField(controller: pkgCtrl, hint: 'Package ID'),
              if (names.isNotEmpty)
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    for (final n in names)
                      ChoiceChip(
                        label: Text(n),
                        selected: drvCtrl.text.trim() == n,
                        onSelected: (_) => setLocal(() => drvCtrl.text = n),
                      ),
                  ],
                ),
              AppTextField(
                controller: drvCtrl,
                hint: strings.isArabic
                    ? 'اسم السائق (مطابق لاسمه في حسابه)'
                    : "Driver's name (exactly as in their account)",
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(strings.assignDriver),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _acting = true);
    final res = await getIt<CollectorRepo>().assignDriver(
      packageId: pkgCtrl.text,
      driverName: drvCtrl.text,
    );
    if (!mounted) return;
    setState(() => _acting = false);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) async {
        AppSnackBar.success(context, strings.assignDriver, msg);
        await _pollDrivers();
        if (_hub != null) _loadPackages(_hub!);
      },
    );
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
            AuraTrailLayer(points: _traveledTrail),
            AuraRouteLayer(
              color: AppColors.orange,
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
            child: HubPin(color: palette.brand, selected: selected),
          ),
        ),
      );
    }

    for (final entry in _driverPoints.entries) {
      final order = _orders.where((o) => o.lookupId == entry.key).firstOrNull;
      final selected = _order?.lookupId == entry.key;
      if (selected) {
        markers.add(
          Marker(
            point: entry.value,
            width: 120,
            height: 120,
            child: LiveLocationMarker(
              headingDegrees: _driverHeadings[entry.key],
              color: AppColors.orange,
              etaLabel: _route == null
                  ? null
                  : AppStrings.of(context).etaMinutes(_route!.etaMinutes),
            ),
          ),
        );
      } else {
        markers.add(
          Marker(
            point: entry.value,
            width: 120,
            height: 70,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: order == null ? null : () => _selectOrder(order),
              child: DriverPin(label: order?.driverName, selected: false),
            ),
          ),
        );
      }
    }

    final me = _me;
    if (me != null &&
        me.latitude >= 21.5 &&
        me.latitude <= 32.5 &&
        me.longitude >= 24.5 &&
        me.longitude <= 37.5) {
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
      child: Text(strings.noOrdersYet, style: AppTextStyles.fieldLabel(context)),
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
                ],
              ),
            ),
          ],
        ),
        if (_orders.isNotEmpty) ...[
          Text(
            strings.navOrders,
            style: AppTextStyles.fieldLabel(context),
          ),
          SizedBox(
            height: 36.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _orders.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (context, i) {
                final o = _orders[i];
                final isTransit = o.status == 'out_for_delivery';
                return GestureDetector(
                  onTap: () => _selectOrder(o),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isTransit
                          ? AppColors.orange.withValues(alpha: 0.14)
                          : palette.fieldFill,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: isTransit ? AppColors.orange : palette.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6.w,
                      children: [
                        Container(
                          width: 7.r,
                          height: 7.r,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _statusColor(palette, o.status),
                          ),
                        ),
                        Text(
                          o.orderNumber,
                          style: AppTextStyles.caption(context).copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        Text(
          '${strings.packagesInHub}${_loadingPackages ? '' : ' (${_packages.length})'}',
          style: AppTextStyles.fieldLabel(context),
        ),
        if (_loadingPackages)
          const LinearProgressIndicator(minHeight: 3)
        else if (_packages.isEmpty)
          Text(strings.noOrdersYet, style: AppTextStyles.cardDescription(context))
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
                    '${pkg.packageId} • ${OrderModel.localizedStatus(pkg.status, strings.isArabic)}'
                    '${pkg.driverName.isEmpty ? '' : ' • ${strings.driverLabel(pkg.driverName)}'}',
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
    final delivered = order.status == 'delivered';
    final hasPkg = (order.packageId ?? '').trim().isNotEmpty;
    final hasDriver = (order.driverName ?? '').trim().isNotEmpty;
    final needsConsolidation =
        order.status == 'ready_for_collection' ||
        (!hasPkg && !transit && !delivered);
    final needsDriver = order.status == 'collected_in_hub' && !hasDriver;
    final hasDriverPoint = _driverPoints.containsKey(order.lookupId);

    final nextStepText = delivered
        ? strings.collectorNextDelivered
        : transit
        ? strings.collectorNextInTransit
        : needsConsolidation
        ? strings.collectorNextConsolidate
        : needsDriver
        ? strings.collectorNextAssign
        : strings.collectorNextDriverStart;

    final nextStepColor = (needsConsolidation || needsDriver)
        ? palette.brand
        : transit
        ? AppColors.orange
        : palette.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.h,
      children: [
        Row(
          children: [
            Expanded(
              child: _route != null
                  ? _etaText(context, strings)
                  : Text(
                      order.orderNumber,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 22.sp),
                    ),
            ),
            _Badge(
              label: OrderModel.localizedStatus(order.status, strings.isArabic),
              color: _statusColor(palette, order.status),
            ),
          ],
        ),
        Text(
          '${order.orderNumber} • ${order.customerName}\n'
          '${order.governorate} - ${order.city}\n${order.address}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.cardDescription(context),
        ),
        if (hasDriver)
          Row(
            spacing: 10.w,
            children: [
              Icon(
                SolarIconsBold.delivery,
                size: 20.r,
                color: AppColors.orange,
              ),
              Expanded(
                child: Text(
                  '${strings.driverLabel(order.driverName!)}'
                  '${(order.driverPhone ?? '').isEmpty ? '' : ' • ${strings.ltrPhone(order.driverPhone!)}'}',
                  style: AppTextStyles.fieldLabel(context),
                ),
              ),
              if ((order.driverPhone ?? '').isNotEmpty)
                IconButton(
                  onPressed: () => _copyPhone(order.driverPhone!),
                  tooltip: strings.copyPhone,
                  icon: Icon(SolarIconsBold.phone, color: palette.brand),
                ),
            ],
          ),
        if (transit && !hasDriverPoint)
          Text(
            strings.driverLocationPending,
            style: AppTextStyles.caption(
              context,
            ).copyWith(color: palette.textSecondary),
          ),
        if (hasPkg)
          Text(
            '${strings.hubPackages}: ${order.packageId}',
            style: AppTextStyles.caption(context),
          ),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(11.r),
          decoration: BoxDecoration(
            color: nextStepColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: nextStepColor.withValues(alpha: 0.28)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.w,
            children: [
              Icon(
                SolarIconsBold.infoCircle,
                size: 17.r,
                color: nextStepColor,
              ),
              Expanded(
                child: Text(
                  nextStepText,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(color: palette.text, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        Row(
          spacing: 10.w,
          children: [
            if (needsConsolidation)
              Expanded(
                child: AppButton(
                  label: strings.consolidateThisOrder,
                  isLoading: _acting,
                  onPressed: () => _consolidateOrder(order),
                  height: 44.h,
                  radius: 14.r,
                  backgroundColor: palette.brand,
                  foregroundColor: palette.onBrand,
                  textStyle: AppTextStyles.caption(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              )
            else if (order.status == 'collected_in_hub')
              Expanded(
                child: AppButton(
                  label: needsDriver
                      ? strings.assignDriver
                      : strings.changeDriver,
                  isLoading: _acting,
                  variant: needsDriver
                      ? AppButtonVariant.filled
                      : AppButtonVariant.outlined,
                  onPressed: () => _assignDriverForOrder(order),
                  height: 44.h,
                  radius: 14.r,
                  backgroundColor: needsDriver ? palette.brand : null,
                  foregroundColor: needsDriver ? palette.onBrand : null,
                  textStyle: AppTextStyles.caption(
                    context,
                  ).copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            Expanded(
              child: AppButton(
                label: strings.backToHub,
                variant: AppButtonVariant.outlined,
                onPressed: () {
                  final h = _hub ?? (_hubs.isEmpty ? null : _hubs.first);
                  if (h != null) _selectHub(h);
                },
                height: 44.h,
                radius: 14.r,
                textStyle: AppTextStyles.caption(
                  context,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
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
        style: AppTextStyles.caption(
          context,
        ).copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
