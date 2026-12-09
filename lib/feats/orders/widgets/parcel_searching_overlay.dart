import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../home/shell/home_colors.dart';

/// Animated map-radar overlay with a sweeping search lens shown while
/// locating an order on the live map.
class ParcelSearchingOverlay extends StatefulWidget {
  const ParcelSearchingOverlay({super.key, this.orderNumber});

  final String? orderNumber;

  @override
  State<ParcelSearchingOverlay> createState() => _ParcelSearchingOverlayState();
}

class _ParcelSearchingOverlayState extends State<ParcelSearchingOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final accent = palette.isDark ? palette.accent : AppColors.navyLight;

    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ColoredBox(
          color: palette.background.withValues(alpha: 0.72),
          child: Center(
            child: Container(
              width: 300.w,
              padding: EdgeInsets.all(20.r),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(color: palette.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: palette.isDark ? 0.36 : 0.12,
                    ),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  // Smooth figure-8 / horizontal sweep across the mini map.
                  final sweepX = math.sin(t * math.pi * 2);
                  final sweepY = math.sin(t * math.pi * 4) * 0.35;
                  final tilt = math.cos(t * math.pi * 2) * 0.16;
                  final pulse = 0.94 + 0.08 * math.sin(t * math.pi * 2).abs();
                  final dotCount = (t * 4).floor() % 4;
                  final dots = '.' * dotCount;

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 16.h,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: SizedBox(
                          width: double.infinity,
                          height: 168.h,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: _MapRadarPainter(
                                    progress: t,
                                    sweepX: sweepX,
                                    sweepY: sweepY,
                                    isDark: palette.isDark,
                                    brandColor: palette.brand,
                                    accentColor: accent,
                                    borderColor: palette.border,
                                    surfaceColor: palette.fieldFill,
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: Align(
                                  alignment: Alignment(
                                    sweepX * 0.56,
                                    sweepY * 0.42,
                                  ),
                                  child: Transform.rotate(
                                    angle: tilt,
                                    child: Transform.scale(
                                      scale: pulse,
                                      child: Container(
                                        width: 56.r,
                                        height: 56.r,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: palette.card.withValues(
                                            alpha: 0.94,
                                          ),
                                          border: Border.all(
                                            color: accent,
                                            width: 2.2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: accent.withValues(
                                                alpha: 0.35,
                                              ),
                                              blurRadius: 18,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          SolarIconsOutline.magnifier,
                                          size: 26.r,
                                          color: accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (widget.orderNumber != null &&
                          widget.orderNumber!.trim().isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 5.h,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 6.w,
                            children: [
                              Container(
                                width: 8.r,
                                height: 8.r,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent.withValues(
                                    alpha: 0.5 + 0.5 * pulse.clamp(0.0, 1.0),
                                  ),
                                ),
                              ),
                              Text(
                                widget.orderNumber!,
                                style: AppTextStyles.caption(context).copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Text(
                        '${strings.searchingParcel}$dots',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.fieldLabel(context).copyWith(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: LinearProgressIndicator(
                          minHeight: 4.h,
                          backgroundColor: palette.fieldFill,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapRadarPainter extends CustomPainter {
  const _MapRadarPainter({
    required this.progress,
    required this.sweepX,
    required this.sweepY,
    required this.isDark,
    required this.brandColor,
    required this.accentColor,
    required this.borderColor,
    required this.surfaceColor,
  });

  final double progress;
  final double sweepX;
  final double sweepY;
  final bool isDark;
  final Color brandColor;
  final Color accentColor;
  final Color borderColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base map surface
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = isDark ? const Color(0xFF131D26) : const Color(0xFFF3F7FB),
    );

    // Subtle city blocks
    final blockPaint = Paint()
      ..color = isDark ? const Color(0xFF1A2733) : const Color(0xFFE7EEF6);
    final blocks = [
      Rect.fromLTWH(w * 0.06, h * 0.08, w * 0.22, h * 0.24),
      Rect.fromLTWH(w * 0.36, h * 0.06, w * 0.26, h * 0.20),
      Rect.fromLTWH(w * 0.70, h * 0.10, w * 0.24, h * 0.26),
      Rect.fromLTWH(w * 0.08, h * 0.44, w * 0.20, h * 0.36),
      Rect.fromLTWH(w * 0.38, h * 0.48, w * 0.24, h * 0.26),
      Rect.fromLTWH(w * 0.68, h * 0.50, w * 0.26, h * 0.38),
    ];
    for (final b in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(b, const Radius.circular(6)),
        blockPaint,
      );
    }

    // Map streets grid
    final roadPaint = Paint()
      ..color = isDark ? const Color(0xFF263645) : Colors.white
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(Offset(0, h * 0.37), Offset(w, h * 0.37), roadPaint);
    canvas.drawLine(Offset(0, h * 0.84), Offset(w, h * 0.76), roadPaint);
    canvas.drawLine(Offset(w * 0.32, 0), Offset(w * 0.32, h), roadPaint);
    canvas.drawLine(Offset(w * 0.66, 0), Offset(w * 0.66, h), roadPaint);

    // Diagonal avenue
    canvas.drawLine(
      Offset(w * 0.05, h * 0.92),
      Offset(w * 0.95, h * 0.14),
      roadPaint..strokeWidth = 3,
    );

    // Route curve from hub (left) to destination (right)
    final hub = Offset(w * 0.20, h * 0.72);
    final dest = Offset(w * 0.78, h * 0.30);
    final routePath = Path()
      ..moveTo(hub.dx, hub.dy)
      ..quadraticBezierTo(w * 0.46, h * 0.26, dest.dx, dest.dy);

    final routePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.48)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    _drawDashedPath(canvas, routePath, routePaint);

    // Radar pulse rings around destination
    for (var i = 0; i < 2; i++) {
      final phase = (progress + i * 0.5) % 1.0;
      final radius = 8 + phase * 30;
      canvas.drawCircle(
        dest,
        radius,
        Paint()
          ..color = accentColor.withValues(alpha: (1 - phase) * 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Hub dot & Destination pin
    canvas.drawCircle(hub, 6, Paint()..color = brandColor);
    canvas.drawCircle(hub, 3, Paint()..color = surfaceColor);

    canvas.drawCircle(dest, 7, Paint()..color = accentColor);
    canvas.drawCircle(dest, 3, Paint()..color = Colors.white);

    // Soft glowing spotlight beneath the sweeping lens
    final lensCenter = Offset(
      w * 0.5 + sweepX * w * 0.28,
      h * 0.5 + sweepY * h * 0.21,
    );
    canvas.drawCircle(
      lensCenter,
      36,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accentColor.withValues(alpha: 0.26),
            accentColor.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: lensCenter, radius: 36)),
    );
  }

  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 6.0;
      const gap = 5.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapRadarPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
