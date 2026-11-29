import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

/// Search input with a clear button. Styled like [AppTextField] but exposes
/// the focus node and submit callback the Explore page needs.
class ExploreSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const ExploreSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16.r),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return TextField(
      controller: controller,
      focusNode: focusNode,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppTextStyles.fieldText(context),
      cursorColor: palette.accent,
      decoration: InputDecoration(
        hintText: strings.exploreSearchHint,
        hintStyle: AppTextStyles.fieldHint(context),
        filled: true,
        fillColor: palette.fieldFill,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        prefixIcon: Icon(
          SolarIconsOutline.magnifier,
          color: palette.textSecondary,
          size: 22.r,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            if (value.text.isEmpty) return const SizedBox.shrink();
            return IconButton(
              tooltip: strings.clearSearch,
              onPressed: onClear,
              icon: Icon(
                SolarIconsOutline.closeCircle,
                color: palette.textSecondary,
                size: 22.r,
              ),
            );
          },
        ),
        border: _border(palette.border),
        enabledBorder: _border(palette.border),
        focusedBorder: _border(palette.accent, 1.6),
      ),
    );
  }
}
