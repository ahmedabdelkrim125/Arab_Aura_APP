import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14.h,
      children: [
        Row(
          spacing: 8.w,
          children: [
            Text(
              strings.productSizes,
              style: AppTextStyles.cardTitle(
                context,
              ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            if (selected != null)
              Flexible(
                child: Text(
                  selected!,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 13.sp, color: palette.textSecondary),
                ),
              ),
          ],
        ),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            for (final size in sizes)
              _SizeTile(
                label: size,
                selected: size == selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelected(size);
                },
              ),
          ],
        ),
      ],
    );
  }
}

class _SizeTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SizeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final side = 56.r;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: selected ? 1.06 : 1,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                constraints: BoxConstraints(minWidth: side, minHeight: side),
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: selected ? palette.brand : palette.card,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: selected ? palette.brand : palette.border,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: palette.brand.withValues(alpha: 0.35),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                // A min-size Row (instead of `alignment`) keeps the tile as
                // wide as its label instead of stretching to the full row.
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.cardTitle(context).copyWith(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w800,
                        color: selected ? palette.onBrand : palette.text,
                      ),
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                top: -6.r,
                end: -6.r,
                child: AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutBack,
                  child: Container(
                    width: 20.r,
                    height: 20.r,
                    decoration: BoxDecoration(
                      color: palette.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.background, width: 2),
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      size: 12.r,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
