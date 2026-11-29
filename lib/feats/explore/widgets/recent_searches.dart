import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

class RecentSearches extends StatelessWidget {
  final List<String> terms;
  final ValueChanged<String> onSelected;
  final VoidCallback onClear;

  const RecentSearches({
    super.key,
    required this.terms,
    required this.onSelected,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.recentSearches,
                  style: AppTextStyles.cardTitle(
                    context,
                  ).copyWith(fontSize: 15.sp, fontWeight: FontWeight.w700),
                ),
              ),
              GestureDetector(
                onTap: onClear,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
                  child: Text(
                    strings.clearAll,
                    style: AppTextStyles.link(context),
                  ),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final term in terms)
                GestureDetector(
                  onTap: () => onSelected(term),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 8.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6.w,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 16.r,
                          color: palette.textSecondary,
                        ),
                        Flexible(
                          child: Text(
                            term,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption(
                              context,
                            ).copyWith(fontSize: 13.sp, color: palette.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
