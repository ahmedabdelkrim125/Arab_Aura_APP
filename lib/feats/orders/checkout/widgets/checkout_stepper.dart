import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../../home/shell/home_colors.dart';
import '../../data/logic/checkout_state.dart';

class CheckoutStepper extends StatelessWidget {
  final CheckoutStep current;

  const CheckoutStepper({super.key, required this.current});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final labels = [
      strings.stepReview,
      strings.stepAddress,
      strings.stepShipping,
      strings.stepConfirm,
    ];

    return Semantics(
      label: '${current.index + 1} / ${labels.length}',
      child: Row(
        spacing: 8.w,
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8.h,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: i <= current.index
                          ? palette.brand
                          : palette.border,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(context).copyWith(
                      fontSize: 12.sp,
                      fontWeight: i == current.index
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: i <= current.index
                          ? palette.brand
                          : palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
