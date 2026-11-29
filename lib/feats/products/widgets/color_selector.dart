import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../home/shell/home_colors.dart';
import '../data/models/product_options.dart';

class ColorSelector extends StatelessWidget {
  final List<ColorOption> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  const ColorSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    ColorOption? current;
    for (final option in options) {
      if (option.value == selected) current = option;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Row(
          spacing: 8.w,
          children: [
            Text(
              strings.productColors,
              style: AppTextStyles.cardTitle(
                context,
              ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            if (current != null)
              Flexible(
                child: Text(
                  current.label(strings.isArabic),
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 13.sp, color: palette.textSecondary),
                ),
              ),
          ],
        ),
        Wrap(
          spacing: 14.w,
          runSpacing: 12.h,
          children: [
            for (final option in options)
              option.color == null
                  ? _ColorPill(
                      label: option.label(strings.isArabic),
                      selected: option.value == selected,
                      onTap: () => onSelected(option.value),
                    )
                  : _ColorSwatch(
                      option: option,
                      label: option.label(strings.isArabic),
                      selected: option.value == selected,
                      onTap: () => onSelected(option.value),
                    ),
          ],
        ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final ColorOption option;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ColorSwatch({
    required this.option,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final color = option.color!;
    final checkColor = color.computeLuminance() > 0.5
        ? Colors.black
        : Colors.white;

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
          width: 44.r,
          height: 44.r,
          padding: EdgeInsets.all(3.r),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? palette.brand : Colors.transparent,
              width: 2,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: selected
                ? Icon(
                    SolarIconsBold.checkCircle,
                    size: 18.r,
                    color: checkColor,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _ColorPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ColorPill({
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
          height: 44.r,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: selected ? palette.brand : palette.card,
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: selected ? palette.brand : palette.border,
            ),
          ),
          // Min-size Row instead of `alignment`, so the pill hugs its label.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.caption(context).copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: selected ? palette.onBrand : palette.brand,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
