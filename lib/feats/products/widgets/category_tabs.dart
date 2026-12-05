import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../../home/shell/home_colors.dart';
import '../data/models/product_category.dart';

class CategoryTabs extends StatelessWidget {
  final List<ProductCategory> categories;
  final ProductCategory selected;
  final ValueChanged<ProductCategory> onSelected;

  const CategoryTabs({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      itemCount: categories.length,
      separatorBuilder: (_, _) => SizedBox(width: 10.w),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryChip(
          category: category,
          selected: category == selected,
          onTap: () {
            HapticFeedback.selectionClick();
            onSelected(category);
          },
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final ProductCategory category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 18.w),
        decoration: BoxDecoration(
          gradient: selected ? palette.primaryGradient : null,
          color: selected ? null : palette.card,
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(
            color: selected ? Colors.transparent : palette.border,
          ),
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 260),
          style: AppTextStyles.caption(context).copyWith(
            fontSize: 14.sp,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.onPrimary : palette.brand,
          ),
          child: Text(category.label(strings.isArabic)),
        ),
      ),
    );
  }
}
