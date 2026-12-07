import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

/// 4-milestone dotted progress bar inspired by modern parcel-tracking cards:
/// Confirmed → In Hub → Out for Delivery → Delivered.
class OrderProgressTrack extends StatelessWidget {
  const OrderProgressTrack({
    super.key,
    required this.status,
    this.etaText,
  });

  final String status;
  final String? etaText;

  static int stageIndex(String status) {
    return switch (status) {
      'pending' || 'processing' => 0,
      'ready_for_collection' || 'collected_in_hub' => 1,
      'out_for_delivery' => 2,
      'delivered' => 4,
      _ => 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final activeIdx = stageIndex(status);
    final isDelivered = status == 'delivered';
    final accentColor = isDelivered
        ? palette.accent
        : (palette.isDark ? palette.accent : AppColors.navyLight);
    final idleColor = palette.border;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isDelivered && (etaText?.isNotEmpty ?? false))
          Padding(
            padding: EdgeInsets.only(bottom: 6.h),
            child: Row(
              children: [
                for (var i = 0; i < 4; i++) ...[
                  Expanded(
                    flex: i == activeIdx ? 2 : 1,
                    child: i == activeIdx
                        ? Center(
                            child: Text(
                              etaText!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption(context).copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w800,
                                color: palette.text,
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              _MilestoneDot(
                done: i < activeIdx,
                active: i == activeIdx,
                accentColor: accentColor,
                idleColor: idleColor,
                cardColor: palette.card,
              ),
              if (i < 3)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: SizedBox(
                      height: 4.h,
                      child: CustomPaint(
                        painter: _DottedLinePainter(
                          color: i < activeIdx ? accentColor : idleColor,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _MilestoneDot extends StatelessWidget {
  const _MilestoneDot({
    required this.done,
    required this.active,
    required this.accentColor,
    required this.idleColor,
    required this.cardColor,
  });

  final bool done;
  final bool active;
  final Color accentColor;
  final Color idleColor;
  final Color cardColor;

  @override
  Widget build(BuildContext context) {
    if (active) {
      return Container(
        width: 32.r,
        height: 32.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: cardColor,
          border: Border.all(color: accentColor, width: 2),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.local_shipping_rounded,
          size: 16.r,
          color: accentColor,
        ),
      );
    }

    if (done) {
      return Container(
        width: 24.r,
        height: 24.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: accentColor,
        ),
        child: Icon(Icons.check_rounded, size: 14.r, color: Colors.white),
      );
    }

    return Container(
      width: 24.r,
      height: 24.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        border: Border.all(color: idleColor, width: 1.5),
      ),
      child: Icon(Icons.check_rounded, size: 13.r, color: idleColor),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  _DottedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeCap = StrokeCap.round;
    const dotRadius = 1.6;
    const spacing = 6.0;
    final y = size.height / 2;
    for (double x = dotRadius; x < size.width - dotRadius; x += spacing) {
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_DottedLinePainter old) => old.color != color;
}
