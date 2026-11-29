import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../../home/shell/home_colors.dart';

class CheckoutCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const CheckoutCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionTitle({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.cardTitle(
              context,
            ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
              child: Text(actionLabel!, style: AppTextStyles.link(context)),
            ),
          ),
      ],
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasized;

  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final labelStyle = AppTextStyles.caption(context).copyWith(
      fontSize: emphasized ? 15.sp : 14.sp,
      color: emphasized ? palette.text : palette.textSecondary,
      fontWeight: emphasized ? FontWeight.w700 : FontWeight.w400,
    );
    final valueStyle = AppTextStyles.cardTitle(context).copyWith(
      fontSize: emphasized ? 18.sp : 14.sp,
      fontWeight: emphasized ? FontWeight.w800 : FontWeight.w600,
      color: emphasized ? palette.brand : palette.text,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text(value, style: valueStyle),
      ],
    );
  }
}

/// Selectable row used for delivery and payment options.
class OptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? trailing;
  final bool selected;
  final bool enabled;
  final String? badge;
  final VoidCallback? onTap;

  const OptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.selected = false,
    this.enabled = true,
    this.badge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: GestureDetector(
          onTap: enabled ? onTap : null,
          behavior: HitTestBehavior.opaque,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(
                color: selected ? palette.brand : palette.border,
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              spacing: 12.w,
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: palette.fieldFill,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon, size: 22.r, color: palette.brand),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2.h,
                    children: [
                      Row(
                        spacing: 8.w,
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: AppTextStyles.fieldLabel(
                                context,
                              ).copyWith(fontSize: 14.sp),
                            ),
                          ),
                          if (badge != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 2.h,
                              ),
                              decoration: BoxDecoration(
                                color: palette.fieldFill,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                badge!,
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(fontSize: 11.sp),
                              ),
                            ),
                        ],
                      ),
                      Text(
                        subtitle,
                        style: AppTextStyles.cardDescription(
                          context,
                        ).copyWith(fontSize: 12.sp),
                      ),
                    ],
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: AppTextStyles.cardTitle(context).copyWith(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: palette.brand,
                    ),
                  ),
                Container(
                  width: 22.r,
                  height: 22.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? palette.brand : palette.border,
                      width: selected ? 6 : 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
