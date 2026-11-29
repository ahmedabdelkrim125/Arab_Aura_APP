import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

/// Looks like the search field but is just an entry point: tapping it opens
/// the Explore tab where the real search lives.
class SearchLauncher extends StatelessWidget {
  final VoidCallback onTap;

  const SearchLauncher({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Semantics(
      button: true,
      label: strings.homeSearchHint,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 56.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: palette.fieldFill,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            spacing: 12.w,
            children: [
              Icon(
                SolarIconsOutline.magnifier,
                size: 22.r,
                color: palette.textSecondary,
              ),
              Expanded(
                child: Text(
                  strings.homeSearchHint,
                  style: AppTextStyles.fieldHint(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
