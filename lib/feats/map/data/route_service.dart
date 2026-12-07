import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// A driving route between two points.
class RouteInfo {
  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
    this.isApproximate = false,
  });

  /// Straight-line fallback used when routing is unavailable: distance is the
  /// great-circle distance and duration assumes ~30 km/h city traffic.
  factory RouteInfo.straight(LatLng from, LatLng to) {
    final meters = const Distance().as(LengthUnit.Meter, from, to);
    return RouteInfo(
      points: [from, to],
      distanceMeters: meters,
      durationSeconds: meters / (30000 / 3600),
      isApproximate: true,
    );
  }

  final List<LatLng> points;
  final double distanceMeters;
  final double durationSeconds;

  /// True when this is a straight line instead of a real road route.
  final bool isApproximate;

  double get distanceKm => distanceMeters / 1000;
  int get etaMinutes => (durationSeconds / 60).ceil().clamp(1, 24 * 60);
}

/// Fetches road routes from an OSRM server.
///
/// Uses its **own** [Dio] on purpose: the app-wide client attaches the user's
/// bearer token, which must never be sent to a third party.
///
/// The default host is the public OSRM demo server, which is fine for
/// development but not for production traffic. Point [baseUrl] at your own
/// OSRM / Valhalla / Mapbox-compatible instance before launch.
class RouteService {
  RouteService({Dio? dio, this.baseUrl = defaultBaseUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              responseType: ResponseType.json,
            ),
          );

  static const String defaultBaseUrl =
      'https://router.project-osrm.org/route/v1/driving';

  final Dio _dio;
  final String baseUrl;

  Future<RouteInfo> route(LatLng from, LatLng to) async {
    try {
      final coords =
          '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
      final res = await _dio.get<dynamic>(
        '$baseUrl/$coords',
        queryParameters: const {'overview': 'full', 'geometries': 'geojson'},
      );
      final root = res.data;
      if (root is! Map<String, dynamic>) return RouteInfo.straight(from, to);
      final routes = root['routes'];
      if (routes is! List || routes.isEmpty) {
        return RouteInfo.straight(from, to);
      }
      final first = routes.first;
      if (first is! Map<String, dynamic>) return RouteInfo.straight(from, to);

      final geometry = first['geometry'];
      final rawCoords = geometry is Map<String, dynamic>
          ? geometry['coordinates']
          : null;
      if (rawCoords is! List || rawCoords.length < 2) {
        return RouteInfo.straight(from, to);
      }
      final points = <LatLng>[];
      for (final c in rawCoords) {
        if (c is List && c.length >= 2 && c[0] is num && c[1] is num) {
          points.add(
            LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
          );
        }
      }
      if (points.length < 2) return RouteInfo.straight(from, to);

      return RouteInfo(
        points: points,
        distanceMeters: ((first['distance'] as num?) ?? 0).toDouble(),
        durationSeconds: ((first['duration'] as num?) ?? 0).toDouble(),
      );
    } catch (_) {
      return RouteInfo.straight(from, to);
    }
  }
}
