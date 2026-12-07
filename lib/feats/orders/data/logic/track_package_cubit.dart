import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../admin/data/repo/admin_repo.dart';
import '../../../collector/data/models/hub_models.dart';
import '../../../collector/data/repo/collector_repo.dart';
import '../../../map/data/egypt_geo.dart';
import '../../../map/data/geocoding_service.dart';
import '../../../map/data/live_driver_cache.dart';
import '../../../map/data/route_service.dart';
import '../models/order_model.dart';
import '../repo/orders_repo.dart';
import 'track_package_state.dart';

/// Manages live order tracking, hub/destination geocoding, OSRM routing,
/// and periodic driver GPS polling without `setState` lifecycle races.
class TrackPackageCubit extends Cubit<TrackPackageState> {
  TrackPackageCubit({
    required OrderModel initialOrder,
    required OrdersRepo ordersRepo,
    required CollectorRepo collectorRepo,
    required AdminRepo adminRepo,
    required RouteService routeService,
    required GeocodingService geocoder,
  }) : _ordersRepo = ordersRepo,
       _collectorRepo = collectorRepo,
       _adminRepo = adminRepo,
       _routes = routeService,
       _geocoder = geocoder,
       _celebratedDelivery = initialOrder.status == 'delivered',
       super(TrackPackageState(order: initialOrder));

  static const Duration _pollEvery = Duration(seconds: 8);

  final OrdersRepo _ordersRepo;
  final CollectorRepo _collectorRepo;
  final AdminRepo _adminRepo;
  final RouteService _routes;
  final GeocodingService _geocoder;

  Timer? _pollTimer;
  Timer? _clockTimer;
  bool _canQueryAdminUsers = true;
  bool _celebratedDelivery;
  int _routeGen = 0;

  void start() {
    _pollTimer?.cancel();
    _clockTimer?.cancel();
    _pollTimer = Timer.periodic(_pollEvery, (_) => pollLive(silent: true));
    _clockTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      _safeEmit(state.copyWith(clockTick: state.clockTick + 1));
    });
    unawaited(_initGeo());
  }

  Future<void> _initGeo() async {
    final initial = state.order;
    final dest =
        initial.destinationLocation ??
        EgyptGeo.spread(
          seed: '${initial.lookupId}|${initial.address}',
          governorate: initial.governorate,
          city: initial.city,
        ) ??
        EgyptGeo.defaultCenter;

    LatLng? hub = initial.hubLocation;
    if (hub == null) {
      final hubsRes = await _collectorRepo.getHubs();
      if (isClosed) return;
      hubsRes.fold((_) {}, (hubs) {
        MicroHub? match;
        if (initial.hubCode != null) {
          match = hubs.where((h) => h.code == initial.hubCode).firstOrNull;
        }
        match ??= hubs.isNotEmpty ? hubs.first : null;
        if (match != null) {
          hub =
              match.location ??
              EgyptGeo.lookup(governorate: match.governorate, city: match.city);
        }
      });
    }
    hub ??=
        EgyptGeo.lookup(
          governorate: initial.governorate,
          city: initial.hubCity ?? '6 أكتوبر',
        ) ??
        const LatLng(29.9723, 30.9412);

    _safeEmit(state.copyWith(destination: dest, hubPoint: hub));

    if (initial.destinationLocation == null) {
      final geo = await _geocoder.geocode(
        address: initial.address,
        city: initial.city,
        governorate: initial.governorate,
      );
      if (isClosed) return;
      if (geo != null) {
        _safeEmit(state.copyWith(destination: geo.point));
      }
    }

    await pollLive(silent: false, fit: true);
  }

  Future<void> pollLive({bool silent = false, bool fit = false}) async {
    if (isClosed || state.refreshing) return;
    if (!silent) {
      _safeEmit(state.copyWith(refreshing: true));
    }

    final wasDelivered = state.order.status == 'delivered';
    var nextOrder = state.order;
    var nextHub = state.hubPoint;
    var nextDest = state.destination;

    final res = await _ordersRepo.getOrder(state.order.lookupId);
    if (isClosed) return;
    res.fold((_) {}, (fresh) {
      nextOrder = fresh;
      if (fresh.hubLocation != null) nextHub = fresh.hubLocation;
      if (fresh.destinationLocation != null) {
        nextDest = fresh.destinationLocation;
      }
    });

    final triggerCelebrate =
        !wasDelivered &&
        nextOrder.status == 'delivered' &&
        !_celebratedDelivery;
    if (triggerCelebrate) {
      _celebratedDelivery = true;
    }

    LatLng? liveDriver = nextOrder.driverLocation;
    double? heading;

    if (liveDriver == null &&
        _canQueryAdminUsers &&
        (nextOrder.driverId != null ||
            (nextOrder.driverName?.isNotEmpty ?? false))) {
      final usersRes = await _adminRepo.getUsers();
      if (isClosed) return;
      usersRes.fold((_) => _canQueryAdminUsers = false, (users) {
        for (final u in users) {
          if (u.role != 'driver') continue;
          final idMatch =
              nextOrder.driverId != null && u.id == nextOrder.driverId;
          final nameMatch =
              (nextOrder.driverName?.trim().isNotEmpty ?? false) &&
              u.name.trim().toLowerCase() ==
                  nextOrder.driverName!.trim().toLowerCase();
          if ((idMatch || nameMatch) &&
              u.currentLat != null &&
              u.currentLng != null &&
              u.currentLat != 0 &&
              u.currentLng != 0) {
            liveDriver = LatLng(u.currentLat!, u.currentLng!);
            break;
          }
        }
      });
    }

    if (liveDriver == null) {
      final cached = await LiveDriverCache.read(
        driverId: nextOrder.driverId,
        driverName: nextOrder.driverName,
      );
      if (isClosed) return;
      if (cached != null) {
        liveDriver = cached.point;
        heading = cached.heading;
      }
    }

    _safeEmit(
      state.copyWith(
        order: nextOrder,
        hubPoint: nextHub,
        destination: nextDest,
        refreshing: false,
        lastSyncAt: DateTime.now(),
        driverPoint: liveDriver ?? state.driverPoint,
        driverHeading: heading ?? state.driverHeading,
        shouldCelebrateDelivery:
            triggerCelebrate || state.shouldCelebrateDelivery,
      ),
    );

    await _rebuildRoutes(fit: fit);
  }

  Future<void> _rebuildRoutes({bool fit = false}) async {
    final dest = state.destination;
    final hub = state.hubPoint;
    if (dest == null || isClosed) return;

    final isTransit = state.order.status == 'out_for_delivery';
    final isDelivered = state.order.status == 'delivered';
    final driverPoint = state.driverPoint;
    final origin = (isTransit && driverPoint != null) ? driverPoint : hub;
    if (origin == null) return;

    final token = ++_routeGen;
    if (isDelivered) {
      final covered = hub == null ? null : await _routes.route(hub, dest);
      if (isClosed || token != _routeGen) return;
      _safeEmit(
        state.copyWith(
          activeRoute: covered,
          traveledTrail: covered?.points ?? const [],
          shouldFitCamera: fit,
        ),
      );
      return;
    }

    final tooFar = const Distance().as(LengthUnit.Meter, origin, dest) > 250000;
    if (tooFar) {
      _safeEmit(
        state.copyWith(
          activeRoute: RouteInfo.straight(hub ?? origin, dest),
          traveledTrail: const [],
          shouldFitCamera: fit,
        ),
      );
      return;
    }

    final active = await _routes.route(origin, dest);
    List<LatLng> trail = const [];
    if (isTransit &&
        hub != null &&
        driverPoint != null &&
        const Distance().as(LengthUnit.Meter, hub, driverPoint) > 40 &&
        const Distance().as(LengthUnit.Meter, hub, driverPoint) <= 250000) {
      final covered = await _routes.route(hub, driverPoint);
      trail = covered.points;
    }
    if (isClosed || token != _routeGen) return;
    _safeEmit(
      state.copyWith(
        activeRoute: active,
        traveledTrail: trail,
        shouldFitCamera: fit,
      ),
    );
  }

  void acknowledgeCameraFit() {
    if (state.shouldFitCamera) {
      _safeEmit(state.copyWith(shouldFitCamera: false));
    }
  }

  void acknowledgeCelebration() {
    if (state.shouldCelebrateDelivery) {
      _safeEmit(state.copyWith(shouldCelebrateDelivery: false));
    }
  }

  void _safeEmit(TrackPackageState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() {
    _pollTimer?.cancel();
    _clockTimer?.cancel();
    return super.close();
  }
}
