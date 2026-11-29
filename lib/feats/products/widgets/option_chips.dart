import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';

class OptionChips extends StatelessWidget {
  final String title;
  final List<String> values;

  const OptionChips({super.key, required this.title, required this.values});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10.h,
      children: [
        Text(
          title,
          style: AppTextStyles.cardTitle(
            context,
          ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: [
            for (final value in values)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: palette.border),
                ),
                child: Text(
                  value,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 13.sp, color: palette.brand),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
