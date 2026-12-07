import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_colors.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_loader.dart';

import '../../home/shell/home_colors.dart';

/// Frosted-glass overlay displayed while resolving a parcel tracking lookup.
class ParcelSearchingOverlay extends StatelessWidget {
  const ParcelSearchingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ColoredBox(
          color: palette.background.withValues(alpha: 0.76),
          child: Center(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 28.w, vertical: 24.h),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(26.r),
                border: Border.all(color: palette.border),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 14.h,
                children: [
                  AppLoader(color: palette.brand, size: 48.r, inline: true),
                  Text(
                    strings.searchingParcel,
                    style: AppTextStyles.fieldLabel(context).copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
