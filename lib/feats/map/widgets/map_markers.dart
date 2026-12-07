import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import '../../home/shell/home_colors.dart';

/// "You are here" / live driver marker with a pulsing halo and a heading
/// arrow, similar to the car marker in ride-hailing apps.
class LiveLocationMarker extends StatefulWidget {
  const LiveLocationMarker({
    super.key,
    this.headingDegrees,
    this.color,
    this.etaLabel,
  });

  /// Short text shown in a bubble above the dot (e.g. "7 min").
  final String? etaLabel;

  /// Compass heading in degrees (0 = north). Null or negative hides the arrow
  /// rotation (shows a plain dot).
  final double? headingDegrees;
  final Color? color;

  @override
  State<LiveLocationMarker> createState() => _LiveLocationMarkerState();
}

class _LiveLocationMarkerState extends State<LiveLocationMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final color = widget.color ?? palette.accent;
    final heading = widget.headingDegrees;
    final hasHeading = heading != null && heading >= 0;

    final eta = widget.etaLabel;

    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = Curves.easeOut.transform(_pulse.value);
              return Container(
                width: 56 * (0.45 + 0.55 * t),
                height: 56 * (0.45 + 0.55 * t),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.28 * (1 - t)),
                ),
              );
            },
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
              border: Border.all(color: Colors.white, width: 3.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: hasHeading
                ? Transform.rotate(
                    angle: heading! * math.pi / 180,
                    child: const Icon(
                      Icons.navigation_rounded,
                      size: 12,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          if (eta != null)
            Positioned(
              top: 2,
              child: _EtaBubble(label: eta, color: color),
            ),
        ],
      ),
    );
  }
}

/// White pill with a truck icon and the ETA, like the bubble above the courier
/// in delivery-tracking apps.
class _EtaBubble extends StatelessWidget {
  const _EtaBubble({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 5,
            children: [
              Icon(Icons.local_shipping_rounded, size: 16, color: color),
              Text(
                label,
                style: TextStyle(
                  color: palette.text,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        CustomPaint(
          size: const Size(12, 6),
          painter: _TailPainter(palette.card),
        ),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}

/// Drop-off marker: a teardrop pin (tip at the coordinate) with an optional
/// label bubble above it when selected.
class DestinationPin extends StatelessWidget {
  const DestinationPin({
    super.key,
    this.label,
    this.selected = true,
    this.color,
  });

  final String? label;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final fill = color ?? palette.brand;
    final size = selected ? 46.0 : 32.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && selected)
          Container(
            margin: const EdgeInsets.only(bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.text,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Icon(
                Icons.location_on_rounded,
                size: size,
                color: fill,
                shadows: const [
                  Shadow(
                    color: Color(0x55000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              Positioned(
                top: size * 0.2,
                child: Container(
                  width: size * 0.3,
                  height: size * 0.3,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Micro-hub marker: white badge with a store icon.
class HubPin extends StatelessWidget {
  const HubPin({super.key, required this.color, this.selected = false});

  final Color color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final size = selected ? 46.0 : 38.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: color, width: selected ? 3 : 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(Icons.storefront_rounded, color: color, size: size * 0.55),
    );
  }
}

/// Another driver on the road (collector tracking view).
class DriverPin extends StatelessWidget {
  const DriverPin({super.key, this.label, this.selected = false});

  final String? label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null && selected)
          Container(
            margin: const EdgeInsets.only(bottom: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              label!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.text,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Container(
          width: selected ? 38 : 32,
          height: selected ? 38 : 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.brand,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            SolarIconsBold.delivery,
            size: selected ? 20 : 17,
            color: palette.onBrand,
          ),
        ),
      ],
    );
  }
}

/// Convenience to build a [Marker] centred on [point].
Marker auraMarker({
  required LatLng point,
  required Widget child,
  double width = 56,
  double height = 56,
  Alignment alignment = Alignment.center,
}) {
  return Marker(
    point: point,
    width: width,
    height: height,
    alignment: alignment,
    child: child,
  );
}
