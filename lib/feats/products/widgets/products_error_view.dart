import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

class ProductsErrorView extends StatelessWidget {
  final Failure failure;
  final VoidCallback onRetry;

  const ProductsErrorView({
    super.key,
    required this.failure,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12.h,
          children: [
            Icon(
              SolarIconsOutline.dangerCircle,
              size: 56.r,
              color: palette.error,
            ),
            Text(
              FailureMessage.title(strings, failure),
              textAlign: TextAlign.center,
              style: AppTextStyles.cardTitle(context),
            ),
            Text(
              FailureMessage.message(strings, failure),
              textAlign: TextAlign.center,
              style: AppTextStyles.cardDescription(context),
            ),
            SizedBox(height: 4.h),
            AppButton(
              label: strings.retry,
              variant: AppButtonVariant.outlined,
              trailingIcon: SolarIconsOutline.refresh,
              width: 220.w,
              height: 52.h,
              radius: 16.r,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
