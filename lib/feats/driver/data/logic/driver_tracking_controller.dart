import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../map/data/egypt_geo.dart';
import '../../../map/data/location_service.dart';
import '../repo/driver_repo.dart';

/// Streams the driver's GPS position and pushes it to `PUT /driver/location`.
///
/// * Going online starts the GPS stream and sends the first fix immediately.
/// * While online, updates are throttled to at most one request every
///   [minPushInterval] and only when the driver moved at least
///   [minPushMeters] (the GPS stream itself already uses a distance filter).
/// * Going offline (or disposing while online) tells the backend
///   `isOnline: false`.
///
/// Tracking runs while the app is in the foreground. Background tracking
/// needs a platform foreground service and is intentionally not included.
class DriverTrackingController extends ChangeNotifier {
  DriverTrackingController({
    required DriverRepo repo,
    LocationService location = const LocationService(),
  }) : _repo = repo,
       _location = location;

  static const Duration minPushInterval = Duration(seconds: 8);
  static const double minPushMeters = 10;

  final DriverRepo _repo;
  final LocationService _location;

  LatLng? position;

  /// Where the courier has been this session (for the grey trail on the map).
  final List<LatLng> trail = [];
  static const int _maxTrailPoints = 400;
  double? heading;
  LocationAccess access = LocationAccess.granted;
  bool accessChecked = false;
  bool isOnline = false;
  bool busy = false;
  bool lastSyncFailed = false;
  DateTime? lastSyncAt;

  StreamSubscription<Position>? _sub;
  DateTime? _lastPushAt;
  LatLng? _lastPushed;
  bool _disposed = false;

  /// Reads the permission state and, if granted, one location fix so the map
  /// can centre on the driver before they go online.
  Future<void> initLocation({bool request = true}) async {
    access = await _location.ensureAccess(request: request);
    accessChecked = true;
    if (access == LocationAccess.granted && position == null) {
      final fix = await _location.current();
      if (fix != null) _apply(fix);
    }
    _notify();
  }

  Future<void> goOnline() async {
    if (busy || isOnline) return;
    busy = true;
    _notify();

    access = await _location.ensureAccess();
    accessChecked = true;
    if (access != LocationAccess.granted) {
      busy = false;
      _notify();
      return;
    }

    if (position == null) {
      final fix = await _location.current();
      if (fix != null) _apply(fix);
    }

    isOnline = true;
    _notify();
    await _push(force: true);

    await _sub?.cancel();
    _sub = _location.positions().listen(_onPosition, onError: (_) {});
    busy = false;
    _notify();
  }

  Future<void> goOffline() async {
    if (busy || !isOnline) return;
    busy = true;
    await _sub?.cancel();
    _sub = null;
    isOnline = false;
    _notify();
    await _pushOffline();
    busy = false;
    _notify();
  }

  void _onPosition(Position fix) {
    _apply(fix);
    _notify();
    _push();
  }

  void _apply(Position fix) {
    position = LocationService.toLatLng(fix);
    final last = trail.isEmpty ? null : trail.last;
    if (last == null ||
        const Distance().as(LengthUnit.Meter, last, position!) >= 8) {
      trail.add(position!);
      if (trail.length > _maxTrailPoints) trail.removeAt(0);
    }
    if (fix.heading >= 0 && fix.speed > 0.5) heading = fix.heading;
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
    _sub?.cancel();
    if (isOnline) {
      // Best effort: tell the backend the driver is no longer reachable.
      unawaited(_pushOffline());
    }
    super.dispose();
  }
}
