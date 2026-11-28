import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../home/shell/home_colors.dart';

class SizeSelector extends StatelessWidget {
  final List<String> sizes;
  final String? selected;
  final ValueChanged<String> onSelected;

  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Text(
          strings.productSizes,
          style: AppTextStyles.cardTitle(
            context,
          ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
        ),
        Wrap(
          spacing: 10.w,
          runSpacing: 10.h,
          children: [
            for (final size in sizes)
              _SizeBox(
                label: size,
                selected: size == selected,
                onTap: () => onSelected(size),
              ),
          ],
        ),
      ],
    );
  }
}

class _SizeBox extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SizeBox({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: BoxConstraints(minWidth: 52.r),
          height: 48.r,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.brand : palette.card,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(
              color: selected ? palette.brand : palette.border,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.caption(context).copyWith(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: selected ? palette.onBrand : palette.brand,
            ),
          ),
        ),
      ),
    );
  }
}
