import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../auth/data/repo/auth_repo.dart';
import '../../../map/data/egypt_geo.dart';
import '../../../map/data/live_driver_cache.dart';
import '../../../map/data/location_service.dart';
import '../repo/driver_repo.dart';

/// Streams the driver's GPS position and pushes it to `PUT /driver/location`.
///
/// * Going online starts the real GPS stream and sends the first fix at once.
/// * While online, updates are throttled to at most one request every
///   [minPushInterval] and when the driver moved at least [minPushMeters].
/// * Also supports [startSimulation] along a real road route so the flow can be
///   demonstrated or tested on an emulator or indoors where GPS doesn't move.
class DriverTrackingController extends ChangeNotifier {
  DriverTrackingController({
    required DriverRepo repo,
    AuthRepo? authRepo,
    LocationService location = const LocationService(),
  }) : _repo = repo,
       _authRepo = authRepo,
       _location = location;

  static const Duration minPushInterval = Duration(seconds: 4);
  static const double minPushMeters = 5;

  final DriverRepo _repo;
  final AuthRepo? _authRepo;
  final LocationService _location;

  LatLng? position;

  /// Where the courier has been this session (for the grey trail on the map).
  final List<LatLng> trail = [];
  static const int _maxTrailPoints = 400;
  double? heading;
  LocationAccess access = LocationAccess.granted;
  bool accessChecked = false;
  bool isOnline = false;
  bool isSimulating = false;
  bool busy = false;
  bool lastSyncFailed = false;
  DateTime? lastSyncAt;

  String? _driverId;
  String? _driverName;

  StreamSubscription<Position>? _sub;
  Timer? _simTimer;
  List<LatLng> _simPoints = const [];
  int _simIndex = 0;

  DateTime? _lastPushAt;
  LatLng? _lastPushed;
  bool _disposed = false;

  Future<void> _ensureDriverIdentity() async {
    if (_driverId != null || _authRepo == null) return;
    try {
      final user = await _authRepo.getSavedUser();
      _driverId = user?.id;
      _driverName = user?.name;
    } catch (_) {}
  }

  /// Reads the permission state and, if granted, one location fix so the map
  /// can centre on the driver before they go online.
  Future<void> initLocation({bool request = true}) async {
    await _ensureDriverIdentity();
    access = await _location.ensureAccess(request: request);
    accessChecked = true;
    if (access == LocationAccess.granted && position == null) {
      final fix = await _location.current();
      if (fix != null) _apply(fix);
    }
    _notify();
  }

  /// Snaps the local position (for example to the micro-hub when an emulator's
  /// default GPS is in another country) and pushes it if online.
  Future<void> snapToPoint(LatLng point) async {
    await _ensureDriverIdentity();
    _applyPoint(point);
    _notify();
    if (isOnline) {
      await _push(force: true);
    }
  }

  Future<void> goOnline() async {
    if (busy || isOnline) return;
    busy = true;
    _notify();
    await _ensureDriverIdentity();

    access = await _location.ensureAccess();
    accessChecked = true;

    if (access == LocationAccess.granted && position == null) {
      final fix = await _location.current();
      if (fix != null) _apply(fix);
    }

    isOnline = true;
    _notify();
    if (position != null) {
      await _push(force: true);
    }

    await _sub?.cancel();
    if (access == LocationAccess.granted && !isSimulating) {
      _sub = _location
          .positions(distanceFilterMeters: 5)
          .listen(_onPosition, onError: (_) {});
    }
    busy = false;
    _notify();
  }

  Future<void> goOffline() async {
    if (busy || !isOnline) return;
    busy = true;
    stopSimulation(notify: false);
    await _sub?.cancel();
    _sub = null;
    isOnline = false;
    _notify();
    await _pushOffline();
    busy = false;
    _notify();
  }

  /// Drives step-by-step along [routePoints] every 2.5 seconds and pushes real
  /// `PUT /driver/location` updates to the backend so Collector and Customer
  /// live tracking can follow the vehicle on the map.
  Future<void> startSimulation(List<LatLng> routePoints) async {
    if (routePoints.length < 2) return;
    await _ensureDriverIdentity();
    await _sub?.cancel();
    _sub = null;
    _simTimer?.cancel();

    _simPoints = _densifyRoute(routePoints);
    _simIndex = 0;
    isSimulating = true;
    isOnline = true;
    trail.clear();

    _applyPoint(_simPoints.first, nextPoint: _simPoints[1]);
    _notify();
    await _push(force: true);

    _simTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (_disposed || !isSimulating) return;
      _simIndex++;
      if (_simIndex >= _simPoints.length) {
        stopSimulation();
        return;
      }
      final current = _simPoints[_simIndex];
      final next = _simIndex + 1 < _simPoints.length
          ? _simPoints[_simIndex + 1]
          : null;
      _applyPoint(current, nextPoint: next);
      _notify();
      unawaited(_push(force: true));
    });
  }

  void stopSimulation({bool notify = true}) {
    _simTimer?.cancel();
    _simTimer = null;
    if (!isSimulating) return;
    isSimulating = false;
    if (isOnline && access == LocationAccess.granted) {
      _sub?.cancel();
      _sub = _location
          .positions(distanceFilterMeters: 5)
          .listen(_onPosition, onError: (_) {});
    }
    if (notify) _notify();
  }

  List<LatLng> _densifyRoute(List<LatLng> raw) {
    final out = <LatLng>[];
    const dist = Distance();
    for (var i = 0; i < raw.length - 1; i++) {
      final a = raw[i];
      final b = raw[i + 1];
      out.add(a);
      final meters = dist.as(LengthUnit.Meter, a, b);
      final steps = (meters / 180).floor().clamp(0, 15);
      for (var s = 1; s <= steps; s++) {
        final t = s / (steps + 1);
        out.add(
          LatLng(
            a.latitude + (b.latitude - a.latitude) * t,
            a.longitude + (b.longitude - a.longitude) * t,
          ),
        );
      }
    }
    out.add(raw.last);
    return out;
  }

  void _onPosition(Position fix) {
    if (isSimulating) return;
    _apply(fix);
    _notify();
    _push();
  }

  void _apply(Position fix) {
    final pt = LocationService.toLatLng(fix);
    _applyPoint(
      pt,
      explicitHeading: (fix.heading >= 0 && fix.speed > 0.5)
          ? fix.heading
          : null,
    );
  }

  void _applyPoint(
    LatLng pt, {
    LatLng? nextPoint,
    double? explicitHeading,
  }) {
    final prev = position;
    position = pt;
    final last = trail.isEmpty ? null : trail.last;
    if (last == null ||
        const Distance().as(LengthUnit.Meter, last, pt) >= 8) {
      trail.add(pt);
      if (trail.length > _maxTrailPoints) trail.removeAt(0);
    }
    if (explicitHeading != null) {
      heading = explicitHeading;
    } else if (nextPoint != null) {
      heading = _bearingDegrees(pt, nextPoint);
    } else if (prev != null &&
        const Distance().as(LengthUnit.Meter, prev, pt) >= 2) {
      heading = _bearingDegrees(prev, pt);
    }
  }

  static double _bearingDegrees(LatLng from, LatLng to) {
    final lat1 = from.latitude * math.pi / 180;
    final lat2 = to.latitude * math.pi / 180;
    final dLng = (to.longitude - from.longitude) * math.pi / 180;
    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    final brng = math.atan2(y, x) * 180 / math.pi;
    return (brng + 360) % 360;
  }

  Future<void> _push({bool force = false}) async {
    final here = position;
    if (here == null || !isOnline) return;

    final now = DateTime.now();
    if (!force) {
      final last = _lastPushAt;
      if (last != null && now.difference(last) < minPushInterval) return;
      final prev = _lastPushed;
      if (prev != null &&
          const Distance().as(LengthUnit.Meter, prev, here) < minPushMeters) {
        return;
      }
    }

    _lastPushAt = now;
    _lastPushed = here;
    unawaited(
      LiveDriverCache.save(
        point: here,
        isOnline: true,
        heading: heading,
        driverId: _driverId,
        driverName: _driverName,
      ),
    );
    final res = await _repo.updateLocation(
      lat: here.latitude,
      lng: here.longitude,
      isOnline: true,
    );
    res.fold(
      (_) {
        lastSyncFailed = true;
      },
      (_) {
        lastSyncFailed = false;
        lastSyncAt = DateTime.now();
      },
    );
    _notify();
  }

  Future<void> _pushOffline() async {
    final here = position ?? EgyptGeo.defaultCenter;
    unawaited(
      LiveDriverCache.save(
        point: here,
        isOnline: false,
        heading: heading,
        driverId: _driverId,
        driverName: _driverName,
      ),
    );
    await _repo.updateLocation(
      lat: here.latitude,
      lng: here.longitude,
      isOnline: false,
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _simTimer?.cancel();
    _sub?.cancel();
    if (isOnline) {
      unawaited(_pushOffline());
    }
    super.dispose();
  }
}
