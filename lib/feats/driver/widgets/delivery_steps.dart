import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../map/widgets/aura_map.dart';

/// Where a delivery is in the courier's flow.
///
/// `arrived` is a local state (the API has no "arrived" status): it is set when
/// the courier taps "I've arrived" or when they are within a few metres of an
/// exact drop-off point.
enum DeliveryStage { collected, onTheWay, arrived, delivered }

DeliveryStage deliveryStageFor(String status, {required bool arrived}) {
  if (status == 'delivered') return DeliveryStage.delivered;
  if (status == 'out_for_delivery') {
    return arrived ? DeliveryStage.arrived : DeliveryStage.onTheWay;
  }
  return DeliveryStage.collected;
}

/// Four-step progress tracker (collected → on the way → arrived → delivered).
///
/// Steps before the current one show a check; the current step is highlighted.
class DeliverySteps extends StatelessWidget {
  const DeliverySteps({super.key, required this.stage});

  final DeliveryStage stage;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final ink = auraInk(context);

    // Index of the step in progress; everything before it is done.
    final current = switch (stage) {
      DeliveryStage.collected => 0,
      DeliveryStage.onTheWay => 1,
      DeliveryStage.arrived => 2,
      DeliveryStage.delivered => 4,
    };
    final labels = [
      strings.stepCollected,
      strings.stepOnTheWay,
      strings.stepArrived,
      strings.stepDelivered,
    ];
    final icons = [
      Icons.inventory_2_rounded,
      Icons.local_shipping_rounded,
      Icons.place_rounded,
      Icons.check_circle_rounded,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          Expanded(
            child: Column(
              spacing: 6.h,
              children: [
                _Dot(
                  done: i < current,
                  active: i == current,
                  icon: icons[i],
                  ink: ink,
                  doneColor: palette.accent,
                  idleColor: palette.border,
                  idleIcon: palette.textSecondary,
                ),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context).copyWith(
                    fontSize: 11.sp,
                    fontWeight: i == current
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: i <= current ? palette.text : palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({
    required this.done,
    required this.active,
    required this.icon,
    required this.ink,
    required this.doneColor,
    required this.idleColor,
    required this.idleIcon,
  });

  final bool done;
  final bool active;
  final IconData icon;
  final Color ink;
  final Color doneColor;
  final Color idleColor;
  final Color idleIcon;

  @override
  Widget build(BuildContext context) {
    final fill = done ? doneColor : (active ? ink : Colors.transparent);
    final onFill = done
        ? Colors.white
        : (active
              ? (ink.computeLuminance() > 0.5 ? Colors.black : Colors.white)
              : idleIcon);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 34.r,
      height: 34.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fill,
        border: Border.all(
          color: done || active ? fill : idleColor,
          width: 1.6,
        ),
      ),
      child: Icon(done ? Icons.check_rounded : icon, size: 17.r, color: onFill),
    );
  }
}
