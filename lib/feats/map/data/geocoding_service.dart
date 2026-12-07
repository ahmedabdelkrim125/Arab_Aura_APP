import 'package:dio/dio.dart';
import 'package:latlong2/latlong.dart';

/// Result of turning a delivery address into coordinates.
class GeocodeResult {
  const GeocodeResult({required this.point, required this.precise});

  final LatLng point;

  /// True when the match is a building / house, false for a street, suburb or
  /// neighbourhood (still much closer than the city centre).
  final bool precise;
}

/// Address -> coordinates using OpenStreetMap's Nominatim.
///
/// The orders API has no coordinates, so the maps geocode the customer's
/// address on the device. Results are cached in memory and requests are
/// serialised to at most one per [minGap], which is what Nominatim's usage
/// policy asks for. It uses its **own** [Dio] so the user's bearer token is
/// never sent to a third party.
///
/// Egyptian addresses are often informal ("next to the pharmacy"), so many
/// lookups only resolve to a street or district. Callers must fall back to the
/// city centre when this returns null, and label non-[GeocodeResult.precise]
/// results as approximate. The proper long-term fix is for the customer to pin
/// the drop-off on a map at checkout and for the backend to store it.
class GeocodingService {
  GeocodingService({Dio? dio, this.minGap = const Duration(milliseconds: 1100)})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                'User-Agent': 'ArabAuraApp/1.0 (delivery app)',
                'Accept-Language': 'ar,en',
              },
            ),
          );

  final Dio _dio;
  final Duration minGap;

  final Map<String, GeocodeResult?> _cache = {};
  final Map<String, Future<GeocodeResult?>> _pending = {};
  Future<void> _tail = Future.value();
  DateTime _lastRequestAt = DateTime.fromMillisecondsSinceEpoch(0);

  Future<GeocodeResult?> geocode({
    required String address,
    String? city,
    String? governorate,
  }) {
    final key = [
      address,
      city,
      governorate,
    ].map((e) => (e ?? '').trim().toLowerCase()).join('|');
    if (address.trim().isEmpty) return Future.value(null);
    if (_cache.containsKey(key)) return Future.value(_cache[key]);

    return _pending[key] ??= _enqueue(() => _lookup(address, city, governorate))
        .then((result) {
          _cache[key] = result;
          _pending.remove(key);
          return result;
        });
  }

  Future<T> _enqueue<T>(Future<T> Function() job) {
    final next = _tail.then((_) async {
      final wait = minGap - DateTime.now().difference(_lastRequestAt);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
      try {
        return await job();
      } finally {
        _lastRequestAt = DateTime.now();
      }
    });
    _tail = next.then((_) {}, onError: (_) {});
    return next;
  }

  Future<GeocodeResult?> _lookup(
    String address,
    String? city,
    String? governorate,
  ) async {
    final tail = [
      city,
      governorate,
      'مصر',
    ].where((e) => e != null && e.trim().isNotEmpty).join('، ');
    final queries = <String>{
      '$address، $tail',
      '${_stripUnit(address)}، $tail',
    }.where((q) => q.trim().isNotEmpty);

    for (final q in queries) {
      final hit = await _search(q);
      if (hit != null) return hit;
    }
    return null;
  }

  Future<GeocodeResult?> _search(String query) async {
    try {
      final res = await _dio.get<dynamic>(
        '/search',
        queryParameters: {
          'q': query,
          'format': 'jsonv2',
          'limit': 1,
          'countrycodes': 'eg',
          'accept-language': 'ar',
        },
      );
      final data = res.data;
      if (data is! List || data.isEmpty) return null;
      final first = data.first;
      if (first is! Map) return null;
      final lat = double.tryParse('${first['lat']}');
      final lng = double.tryParse('${first['lon']}');
      if (lat == null || lng == null) return null;
      // Egypt's bounding box: guards against a wrong-country match.
      if (lat < 21.5 || lat > 32 || lng < 24.5 || lng > 37) return null;

      final type = '${first['addresstype'] ?? first['type'] ?? ''}';
      const buildingTypes = {
        'house',
        'building',
        'shop',
        'amenity',
        'office',
        'residential',
        'yes',
      };
      return GeocodeResult(
        point: LatLng(lat, lng),
        precise: buildingTypes.contains(type),
      );
    } catch (_) {
      return null;
    }
  }

  /// Drops unit words ("عمارة 14", "شقة 3", "دور 2") that make Nominatim miss.
  static String _stripUnit(String address) {
    return address
        .replaceAll(
          RegExp(r'(عمارة|عماره|بلوك|برج|شقة|شقه|دور|الدور|مبنى)\s*\d*'),
          '',
        )
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .replaceAll(RegExp(r'^[\s\-–،]+|[\s\-–،]+$'), '')
        .trim();
  }
}
