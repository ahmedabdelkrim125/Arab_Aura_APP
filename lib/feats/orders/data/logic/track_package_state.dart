import 'package:latlong2/latlong.dart';

import '../../../map/data/route_service.dart';
import '../models/order_model.dart';

class TrackPackageState {
  const TrackPackageState({
    required this.order,
    this.hubPoint,
    this.destination,
    this.driverPoint,
    this.driverHeading,
    this.activeRoute,
    this.traveledTrail = const [],
    this.refreshing = false,
    this.lastSyncAt,
    this.clockTick = 0,
    this.shouldFitCamera = false,
    this.shouldCelebrateDelivery = false,
  });

  final OrderModel order;
  final LatLng? hubPoint;
  final LatLng? destination;
  final LatLng? driverPoint;
  final double? driverHeading;
  final RouteInfo? activeRoute;
  final List<LatLng> traveledTrail;
  final bool refreshing;
  final DateTime? lastSyncAt;
  final int clockTick;
  final bool shouldFitCamera;
  final bool shouldCelebrateDelivery;

  TrackPackageState copyWith({
    OrderModel? order,
    LatLng? hubPoint,
    LatLng? destination,
    LatLng? driverPoint,
    double? driverHeading,
    RouteInfo? activeRoute,
    List<LatLng>? traveledTrail,
    bool? refreshing,
    DateTime? lastSyncAt,
    int? clockTick,
    bool? shouldFitCamera,
    bool? shouldCelebrateDelivery,
  }) {
    return TrackPackageState(
      order: order ?? this.order,
      hubPoint: hubPoint ?? this.hubPoint,
      destination: destination ?? this.destination,
      driverPoint: driverPoint ?? this.driverPoint,
      driverHeading: driverHeading ?? this.driverHeading,
      activeRoute: activeRoute ?? this.activeRoute,
      traveledTrail: traveledTrail ?? this.traveledTrail,
      refreshing: refreshing ?? this.refreshing,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      clockTick: clockTick ?? this.clockTick,
      shouldFitCamera: shouldFitCamera ?? this.shouldFitCamera,
      shouldCelebrateDelivery:
          shouldCelebrateDelivery ?? this.shouldCelebrateDelivery,
    );
  }
}
