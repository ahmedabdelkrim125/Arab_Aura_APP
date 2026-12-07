import 'dart:convert';

import 'package:latlong2/latlong.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CachedDriverLocation {
  const CachedDriverLocation({
    required this.point,
    required this.isOnline,
    required this.updatedAt,
    this.heading,
    this.driverId,
    this.driverName,
  });

  final LatLng point;
  final bool isOnline;
  final DateTime updatedAt;
  final double? heading;
  final String? driverId;
  final String? driverName;

  bool get isFresh => DateTime.now().difference(updatedAt).inMinutes < 30;

  Map<String, dynamic> toJson() => {
    'lat': point.latitude,
    'lng': point.longitude,
    'isOnline': isOnline,
    'updatedAt': updatedAt.toIso8601String(),
    if (heading != null) 'heading': heading,
    if (driverId != null) 'driverId': driverId,
    if (driverName != null) 'driverName': driverName,
  };

  static CachedDriverLocation? fromJson(Map<String, dynamic> json) {
    final lat = (json['lat'] as num?)?.toDouble();
    final lng = (json['lng'] as num?)?.toDouble();
    final ts = DateTime.tryParse((json['updatedAt'] ?? '').toString());
    if (lat == null || lng == null || ts == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180 || (lat == 0 && lng == 0)) {
      return null;
    }
    return CachedDriverLocation(
      point: LatLng(lat, lng),
      isOnline: json['isOnline'] == true,
      updatedAt: ts,
      heading: (json['heading'] as num?)?.toDouble(),
      driverId: json['driverId']?.toString(),
      driverName: json['driverName']?.toString(),
    );
  }
}

/// Shared local cache of the latest live GPS fix pushed by the driver via
/// `PUT /driver/location`.
///
/// The backend currently saves `currentLat`/`currentLng` on the driver user
/// document without embedding it in `GET /orders/{id}` or
/// `GET /hubs/collector/orders`, so this lets the Collector and Customer screens
/// mirror the driver's real pushed GPS immediately when testing or switching
/// roles on the same device, while always preferring API-provided coordinates
/// whenever available.
class LiveDriverCache {
  LiveDriverCache._();

  static const String _latestKey = 'arab_aura_live_driver_latest';
  static const String _byIdPrefix = 'arab_aura_live_driver_id_';
  static const String _byNamePrefix = 'arab_aura_live_driver_name_';

  static CachedDriverLocation? _memoryLatest;

  static Future<void> save({
    required LatLng point,
    required bool isOnline,
    double? heading,
    String? driverId,
    String? driverName,
  }) async {
    final entry = CachedDriverLocation(
      point: point,
      isOnline: isOnline,
      updatedAt: DateTime.now(),
      heading: heading,
      driverId: driverId,
      driverName: driverName,
    );
    _memoryLatest = entry;
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(entry.toJson());
      await prefs.setString(_latestKey, encoded);
      if (driverId != null && driverId.trim().isNotEmpty) {
        await prefs.setString('$_byIdPrefix${driverId.trim()}', encoded);
      }
      if (driverName != null && driverName.trim().isNotEmpty) {
        await prefs.setString(
          '$_byNamePrefix${driverName.trim().toLowerCase()}',
          encoded,
        );
      }
    } catch (_) {}
  }

  static Future<CachedDriverLocation?> read({
    String? driverId,
    String? driverName,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = <String>[
        if (driverId != null && driverId.trim().isNotEmpty)
          '$_byIdPrefix${driverId.trim()}',
        if (driverName != null && driverName.trim().isNotEmpty)
          '$_byNamePrefix${driverName.trim().toLowerCase()}',
        _latestKey,
      ];
      for (final key in keys) {
        final raw = prefs.getString(key);
        if (raw == null || raw.isEmpty) continue;
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final parsed = CachedDriverLocation.fromJson(decoded);
          if (parsed != null && parsed.isFresh) return parsed;
        }
      }
    } catch (_) {}
    final mem = _memoryLatest;
    if (mem != null && mem.isFresh) return mem;
    return null;
  }
}
