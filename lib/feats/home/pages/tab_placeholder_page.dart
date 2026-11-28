import 'package:flutter/material.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import '../shell/home_colors.dart';

class TabPlaceholderPage extends StatelessWidget {
  final IconData icon;
  final String Function(AppStrings strings) title;

  const TabPlaceholderPage({
    super.key,
    required this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12.h,
          children: [
            Icon(icon, size: 56.r, color: palette.brand),
            Text(title(strings), style: AppTextStyles.cardTitle(context)),
            Text(
              strings.comingSoon,
              style: AppTextStyles.cardDescription(context),
            ),
          ],
        ),
      ),
    );
  }
}
