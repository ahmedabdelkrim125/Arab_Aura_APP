import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';

/// Near-black (light mode) / white (dark mode): the "ink" colour ride-hailing
/// maps use for routes and drop-off pins.
Color auraInk(BuildContext context) =>
    context.colors.isDark ? Colors.white : const Color(0xFF111111);

/// Base map used by the driver and collector screens.
///
/// Tiles are Esri's "World Street Map" (warm, detailed, Arabic labels across
/// Egypt) which gives the look of delivery-tracking apps. Dark mode applies
/// flutter_map's built-in dark filter on top of the same tiles.
///
/// Esri's public tile endpoint needs no key and is fine for development; for a
/// production release use an ArcGIS Location Platform (or other provider)
/// account and put its URL / key in [tileUrl]. The attribution must stay.
class AuraMap extends StatelessWidget {
  const AuraMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    this.initialZoom = 13,
    this.onMapReady,
    this.onTap,
    this.layers = const [],
  });

  /// Note the `{z}/{y}/{x}` order used by ArcGIS tile services.
  static const String tileUrl =
      'https://server.arcgisonline.com/ArcGIS/rest/services/World_Street_Map/MapServer/tile/{z}/{y}/{x}';

  final MapController controller;
  final LatLng initialCenter;
  final double initialZoom;
  final VoidCallback? onMapReady;
  final VoidCallback? onTap;

  /// Extra layers (polylines, markers) drawn above the tiles.
  final List<Widget> layers;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    final tiles = TileLayer(
      urlTemplate: tileUrl,
      userAgentPackageName: 'com.example.arab_ora_app',
      maxNativeZoom: 18,
    );

    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: initialCenter,
        initialZoom: initialZoom,
        minZoom: 5,
        maxZoom: 18,
        backgroundColor: palette.isDark
            ? const Color(0xFF0E1419)
            : const Color(0xFFEFEBE4),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
        onMapReady: onMapReady,
        onTap: (_, _) => onTap?.call(),
      ),
      children: [
        if (palette.isDark)
          darkModeTilesContainerBuilder(context, tiles)
        else
          tiles,
        ...layers,
        const RichAttributionWidget(
          alignment: AttributionAlignment.bottomLeft,
          showFlutterMapAttribution: false,
          attributions: [
            TextSourceAttribution(
              'Esri, HERE, Garmin, © OpenStreetMap contributors',
            ),
          ],
        ),
      ],
    );
  }
}

/// Route line drawn Uber-style: a white casing under a bold brand-coloured
/// stroke (dashed when the route is only a straight-line estimate).
class AuraRouteLayer extends StatelessWidget {
  const AuraRouteLayer({
    super.key,
    required this.points,
    this.color,
    this.approximate = false,
  });

  final List<LatLng> points;

  /// Defaults to [auraInk].
  final Color? color;
  final bool approximate;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return const SizedBox.shrink();
    final palette = context.colors;
    final casing = palette.isDark ? const Color(0xFF0E1419) : Colors.white;
    final stroke = color ?? auraInk(context);

    return PolylineLayer(
      polylines: [
        Polyline(
          points: points,
          strokeWidth: 9,
          color: casing,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
        Polyline(
          points: points,
          strokeWidth: 5,
          color: stroke,
          pattern: approximate
              ? StrokePattern.dashed(segments: const [10, 8])
              : const StrokePattern.solid(),
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      ],
    );
  }
}

/// Breadcrumb of where the courier has already driven (muted grey-blue).
class AuraTrailLayer extends StatelessWidget {
  const AuraTrailLayer({super.key, required this.points});

  final List<LatLng> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return const SizedBox.shrink();
    return PolylineLayer(
      polylines: [
        Polyline(
          points: points,
          strokeWidth: 5,
          color: const Color(0xFF7C8AA5),
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      ],
    );
  }
}
