import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';

import '../../../auth/widgets/phone_field.dart';
import '../../data/models/egypt_governorates.dart';
import '../address_form_controller.dart';
import 'checkout_common.dart';

class AddressStep extends StatelessWidget {
  final AddressFormController form;

  const AddressStep({super.key, required this.form});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Form(
      key: form.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14.h,
        children: [
          SectionTitle(title: strings.shippingAddressTitle),
          AppTextField(
            controller: form.name,
            hint: strings.fullName,
            prefixIcon: SolarIconsOutline.user,
            autofillHints: const [AutofillHints.name],
            validator: Validators.notEmpty(strings),
          ),
          PhoneField(controller: form.phone),
          _GovernorateField(notifier: form.governorate),
          AppTextField(
            controller: form.city,
            hint: strings.cityHint,
            prefixIcon: SolarIconsOutline.mapPoint,
            validator: Validators.notEmpty(strings),
          ),
          AppTextField(
            controller: form.address,
            hint: strings.streetAddressHint,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            validator: Validators.notEmpty(strings),
          ),
        ],
      ),
    );
  }
}

class _GovernorateField extends StatelessWidget {
  final ValueNotifier<String?> notifier;

  const _GovernorateField({required this.notifier});

  Future<void> _pick(BuildContext context, String? current) async {
    FocusScope.of(context).unfocus();
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => _GovernorateSheet(selected: current),
    );
    if (picked != null) notifier.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    // Rebuilt with a new key whenever the value changes (picked by the user or
    // pre-filled asynchronously) so FormField picks up the new initialValue.
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (context, value, _) => FormField<String>(
        key: ValueKey(value),
        initialValue: value,
        validator: (selected) =>
            selected == null ? strings.fieldRequired : null,
        builder: (field) =>
            _FieldBody(field: field, onTap: () => _pick(context, value)),
      ),
    );
  }
}

class _FieldBody extends StatelessWidget {
  final FormFieldState<String> field;
  final VoidCallback onTap;

  const _FieldBody({required this.field, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final selected = EgyptGovernorates.byArabicName(field.value);
    final hasError = field.hasError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6.h,
      children: [
        Semantics(
          button: true,
          label: strings.governorate,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 56.h,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: palette.fieldFill,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: hasError ? palette.error : palette.border,
                ),
              ),
              child: Row(
                spacing: 12.w,
                children: [
                  Icon(
                    SolarIconsOutline.map,
                    size: 22.r,
                    color: palette.textSecondary,
                  ),
                  Expanded(
                    child: Text(
                      selected?.label(strings.isArabic) ??
                          strings.selectGovernorate,
                      style: selected == null
                          ? AppTextStyles.fieldHint(context)
                          : AppTextStyles.fieldText(context),
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: palette.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              field.errorText!,
              style: AppTextStyles.fieldError(context),
            ),
          ),
      ],
    );
  }
}

class _GovernorateSheet extends StatelessWidget {
  final String? selected;

  const _GovernorateSheet({required this.selected});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.75),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 8.h),
            child: Column(
              spacing: 14.h,
              children: [
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    strings.governorate,
                    style: AppTextStyles.cardTitle(
                      context,
                    ).copyWith(fontSize: 18.sp, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.only(bottom: 16.h),
              itemCount: EgyptGovernorates.all.length,
              itemBuilder: (context, index) {
                final item = EgyptGovernorates.all[index];
                final isSelected = item.ar == selected;
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
                  title: Text(
                    item.label(strings.isArabic),
                    style: AppTextStyles.fieldText(context),
                  ),
                  trailing: isSelected
                      ? Icon(SolarIconsBold.checkCircle, color: palette.accent)
                      : null,
                  onTap: () => Navigator.of(context).pop(item.ar),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
