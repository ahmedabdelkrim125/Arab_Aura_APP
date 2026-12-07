import 'dart:math';

import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../../home/shell/home_colors.dart';
import '../data/models/order_model.dart';
import '../widgets/order_progress_track.dart';

/// Celebratory animated confirmation screen displayed when an order reaches
/// `delivered` (after doorstep OTP verification by the driver or live arrival
/// detection for the customer).
class OrderDeliveredSuccessPage extends StatefulWidget {
  const OrderDeliveredSuccessPage({
    super.key,
    required this.order,
    this.isDriverView = false,
  });

  final OrderModel order;
  final bool isDriverView;

  static Future<void> show(
    BuildContext context, {
    required OrderModel order,
    bool isDriverView = false,
  }) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 420),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, animation, _) => FadeTransition(
          opacity: animation,
          child: OrderDeliveredSuccessPage(
            order: order,
            isDriverView: isDriverView,
          ),
        ),
      ),
    );
  }

  @override
  State<OrderDeliveredSuccessPage> createState() =>
      _OrderDeliveredSuccessPageState();
}

class _OrderDeliveredSuccessPageState extends State<OrderDeliveredSuccessPage>
    with TickerProviderStateMixin {
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1900),
  );

  late final List<_ConfettiPiece> _pieces = _generateConfetti(64);

  late final Animation<double> _circleScale = CurvedAnimation(
    parent: _entry,
    curve: const Interval(0.0, 0.55, curve: Curves.elasticOut),
  );
  late final Animation<double> _checkProgress = CurvedAnimation(
    parent: _entry,
    curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _cardFade = CurvedAnimation(
    parent: _entry,
    curve: const Interval(0.45, 0.92, curve: Curves.easeOut),
  );
  late final Animation<Offset> _cardSlide =
      Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _entry,
          curve: const Interval(0.45, 0.95, curve: Curves.easeOutCubic),
        ),
      );
  late final Animation<double> _actionsFade = CurvedAnimation(
    parent: _entry,
    curve: const Interval(0.65, 1.0, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _entry.forward();
    _confetti.forward();
    _pulse.repeat();
  }

  @override
  void dispose() {
    _entry.dispose();
    _confetti.dispose();
    _pulse.dispose();
    super.dispose();
  }

  List<_ConfettiPiece> _generateConfetti(int count) {
    final rng = Random(widget.order.orderNumber.hashCode ^ 42);
    const colors = [
      AppColors.tealLight,
      AppColors.teal,
      AppColors.navy,
      AppColors.navyLight,
      AppColors.customerAccent,
    ];
    return List.generate(count, (i) {
      final angle = -pi / 2 + (rng.nextDouble() - 0.5) * 1.9;
      final speed = 0.25 + rng.nextDouble() * 0.75;
      return _ConfettiPiece(
        angle: angle,
        speed: speed,
        size: 6 + rng.nextDouble() * 7,
        aspect: rng.nextBool() ? 0.5 : 1.0,
        spin: (rng.nextDouble() - 0.5) * 8,
        drift: (rng.nextDouble() - 0.5) * 0.18,
        color: colors[i % colors.length],
        isCircle: i % 4 == 0,
      );
    });
  }

  void _replayCelebration() {
    _confetti.forward(from: 0);
    _entry.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final order = widget.order;
    final title = widget.isDriverView
        ? strings.deliveryCompletedDriverTitle
        : strings.orderDeliveredTitle;
    final subtitle = widget.isDriverView
        ? strings.orderDeliveredDriverSubtitle
        : strings.orderDeliveredCustomerSubtitle;

    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.48, 1.0],
                  colors: [
                    palette.accent.withValues(alpha: palette.isDark ? 0.20 : 0.14),
                    AppColors.navyLight.withValues(alpha: palette.isDark ? 0.10 : 0.06),
                    palette.background,
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _confetti,
                builder: (_, _) => CustomPaint(
                  painter: _ConfettiPainter(
                    pieces: _pieces,
                    progress: _confetti.value,
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(22.w, 18.h, 22.w, 28.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: palette.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  GestureDetector(
                    onTap: _replayCelebration,
                    child: SizedBox(
                      width: 170.r,
                      height: 170.r,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          AnimatedBuilder(
                            animation: _pulse,
                            builder: (_, _) => CustomPaint(
                              size: Size(170.r, 170.r),
                              painter: _PulseRingsPainter(
                                progress: _pulse.value,
                                color: palette.accent,
                              ),
                            ),
                          ),
                          ScaleTransition(
                            scale: _circleScale,
                            child: Container(
                              width: 108.r,
                              height: 108.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    palette.accent,
                                    AppColors.teal,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: palette.accent.withValues(alpha: 0.40),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: AnimatedBuilder(
                                animation: _checkProgress,
                                builder: (_, _) => CustomPaint(
                                  painter: _CheckmarkPainter(
                                    progress: _checkProgress.value,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  FadeTransition(
                    opacity: _cardFade,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6.w,
                        children: [
                          Icon(
                            SolarIconsBold.verifiedCheck,
                            size: 16.r,
                            color: palette.accent,
                          ),
                          Text(
                            strings.otpVerifiedBadge,
                            style: AppTextStyles.caption(context).copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 14.h),
                  FadeTransition(
                    opacity: _cardFade,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp, fontWeight: FontWeight.w900),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  FadeTransition(
                    opacity: _cardFade,
                    child: Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardDescription(
                        context,
                      ).copyWith(height: 1.5),
                    ),
                  ),
                  SizedBox(height: 22.h),
                  SlideTransition(
                    position: _cardSlide,
                    child: FadeTransition(
                      opacity: _cardFade,
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(18.r),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(22.r),
                          border: Border.all(color: palette.border),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: palette.isDark ? 0.25 : 0.06,
                              ),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 14.h,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 2.h,
                                  children: [
                                    Text(
                                      strings.bookingLabel,
                                      style: AppTextStyles.caption(context),
                                    ),
                                    Text(
                                      order.orderNumber,
                                      style: AppTextStyles.authTitle(context)
                                          .copyWith(
                                            fontSize: 20.sp,
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.accent.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Text(
                                    OrderModel.localizedStatus(
                                      'delivered',
                                      strings.isArabic,
                                    ),
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          color: palette.accent,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const OrderProgressTrack(status: 'delivered'),
                            Divider(color: palette.border, height: 1),
                            _SummaryRow(
                              icon: SolarIconsBold.userRounded,
                              label: widget.isDriverView
                                  ? strings.customerLabel
                                  : strings.deliveryAgentLabel,
                              value: widget.isDriverView
                                  ? order.customerName
                                  : ((order.driverName ?? '').isNotEmpty
                                        ? strings.driverLabel(order.driverName!)
                                        : 'Arab Aura Express'),
                            ),
                            _SummaryRow(
                              icon: SolarIconsBold.mapPointWave,
                              label: strings.toLabel,
                              value:
                                  '${order.city}, ${order.governorate}\n${order.address}',
                            ),
                            _SummaryRow(
                              icon: SolarIconsBold.walletMoney,
                              label: strings.orderCostLabel,
                              value:
                                  '${strings.priceLabel(order.totalAmount)} • ${order.paymentMethod.toUpperCase()}',
                              highlightColor: palette.brand,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  FadeTransition(
                    opacity: _actionsFade,
                    child: Column(
                      spacing: 10.h,
                      children: [
                        AppButton(
                          label: widget.isDriverView
                              ? strings.backToDeliveries
                              : strings.backToOrders,
                          onPressed: () => Navigator.of(context).pop(),
                          height: 52.h,
                          radius: 16.r,
                          backgroundColor: palette.brand,
                          foregroundColor: palette.onBrand,
                        ),
                        if (!widget.isDriverView)
                          AppButton(
                            label: strings.viewTrackingDetails,
                            variant: AppButtonVariant.outlined,
                            onPressed: () => Navigator.of(context).pop(),
                            height: 48.h,
                            radius: 16.r,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.highlightColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.w,
      children: [
        Icon(icon, size: 18.r, color: highlightColor ?? palette.accent),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2.h,
            children: [
              Text(
                label,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(color: palette.textSecondary),
              ),
              Text(
                value,
                style: AppTextStyles.fieldLabel(context).copyWith(
                  color: highlightColor ?? palette.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PulseRingsPainter extends CustomPainter {
  _PulseRingsPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2;
    for (var i = 0; i < 2; i++) {
      final t = (progress + i * 0.5) % 1.0;
      final radius = maxR * (0.62 + 0.38 * t);
      final alpha = (1.0 - t) * 0.34;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * (1.0 - t * 0.5);
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PulseRingsPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _CheckmarkPainter extends CustomPainter {
  _CheckmarkPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.27, size.height * 0.53)
      ..lineTo(size.width * 0.44, size.height * 0.69)
      ..lineTo(size.width * 0.74, size.height * 0.35);

    final metric = path.computeMetrics().first;
    final extract = metric.extractPath(0, metric.length * progress.clamp(0, 1));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(extract, paint);
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.angle,
    required this.speed,
    required this.size,
    required this.aspect,
    required this.spin,
    required this.drift,
    required this.color,
    required this.isCircle,
  });

  final double angle;
  final double speed;
  final double size;
  final double aspect;
  final double spin;
  final double drift;
  final Color color;
  final bool isCircle;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({required this.pieces, required this.progress});

  final List<_ConfettiPiece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final origin = Offset(size.width * 0.5, size.height * 0.26);
    final burst = Curves.easeOutCubic.transform(progress.clamp(0.0, 0.55) / 0.55);
    final fall = progress * progress * size.height * 0.55;
    final fade = progress > 0.7 ? (1.0 - (progress - 0.7) / 0.3) : 1.0;

    for (final p in pieces) {
      final dist = burst * p.speed * size.width * 0.68;
      final dx =
          origin.dx +
          cos(p.angle) * dist +
          sin(progress * pi * 3) * p.drift * size.width;
      final dy = origin.dy + sin(p.angle) * dist + fall;
      final paint = Paint()..color = p.color.withValues(alpha: fade.clamp(0, 1));

      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(p.spin * progress * pi);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size * 0.45, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.size,
              height: p.size * p.aspect,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
