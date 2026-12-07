import 'package:latlong2/latlong.dart';

/// Tolerant coordinate parsing for API payloads.
///
/// The mobile collection doesn't document coordinate fields, so this accepts
/// the common shapes: `{lat, lng}`, `{latitude, longitude}`, `{lat, lon}` and
/// GeoJSON `{coordinates: [lng, lat]}`, either directly on the object or
/// nested under one of [keys].
class GeoParse {
  GeoParse._();

  static LatLng? fromJson(
    Map<String, dynamic> json, {
    List<String> keys = const ['location', 'coordinates', 'coords'],
    bool direct = true,
  }) {
    if (direct) {
      final p = _fromFlat(json);
      if (p != null) return p;
    }
    for (final key in keys) {
      final raw = json[key];
      if (raw is Map<String, dynamic>) {
        final p = _fromFlat(raw);
        if (p != null) return p;
      }
    }
    return null;
  }

  static LatLng? _fromFlat(Map<String, dynamic> m) {
    final lat = _num(
      m['lat'] ?? m['latitude'] ?? m['currentLat'] ?? m['deliveryLat'],
    );
    final lng = _num(
      m['lng'] ??
          m['lon'] ??
          m['long'] ??
          m['longitude'] ??
          m['currentLng'] ??
          m['deliveryLng'],
    );
    if (lat != null && lng != null) return _valid(lat, lng);

    final coords = m['coordinates'];
    if (coords is List && coords.length >= 2) {
      final x = _num(coords[0]);
      final y = _num(coords[1]);
      if (x != null && y != null) return _valid(y, x); // GeoJSON = [lng, lat]
    }
    return null;
  }

  static double? _num(dynamic v) {
    if (v is num) return v.toDouble();
    if (v is String) return double.tryParse(v.trim());
    return null;
  }

  static LatLng? _valid(double lat, double lng) {
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    if (lat == 0 && lng == 0) return null;
    return LatLng(lat, lng);
  }
}
