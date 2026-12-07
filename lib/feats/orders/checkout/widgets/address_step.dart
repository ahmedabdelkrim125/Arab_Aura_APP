import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';

import '../../../auth/widgets/phone_field.dart';
import '../../../map/data/egypt_geo.dart';
import '../../../map/data/location_service.dart';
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
          _GpsPinButton(form: form),
        ],
      ),
    );
  }
}

class _GpsPinButton extends StatefulWidget {
  const _GpsPinButton({required this.form});

  final AddressFormController form;

  @override
  State<_GpsPinButton> createState() => _GpsPinButtonState();
}

class _GpsPinButtonState extends State<_GpsPinButton> {
  bool _busy = false;

  Future<void> _pin() async {
    if (_busy) return;
    setState(() => _busy = true);
    const service = LocationService();
    final access = await service.ensureAccess(request: true);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    if (access == LocationAccess.granted) {
      final pos = await service.current();
      if (!mounted) return;
      if (pos != null &&
          pos.latitude >= 21.5 &&
          pos.latitude <= 32.5 &&
          pos.longitude >= 24.5 &&
          pos.longitude <= 37.5) {
        widget.form.setCoordinates(pos.latitude, pos.longitude);
        setState(() => _busy = false);
        AppSnackBar.success(context, strings.locationPinned, '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}');
        return;
      }
    }
    // Fallback to selected city/governorate centre when emulator GPS is outside Egypt.
    final fallback = EgyptGeo.lookup(
      governorate: widget.form.governorate.value,
      city: widget.form.city.text,
    );
    setState(() => _busy = false);
    if (fallback != null) {
      widget.form.setCoordinates(fallback.latitude, fallback.longitude);
      AppSnackBar.success(
        context,
        strings.locationPinned,
        '${fallback.latitude.toStringAsFixed(4)}, ${fallback.longitude.toStringAsFixed(4)}',
      );
    } else {
      AppSnackBar.info(
        context,
        strings.locationDeniedTitle,
        strings.locationDeniedBody,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    return ValueListenableBuilder<double?>(
      valueListenable: widget.form.lat,
      builder: (context, latVal, _) {
        final pinned = latVal != null && widget.form.lng.value != null;
        return InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: _pin,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: pinned
                  ? palette.accent.withValues(alpha: 0.1)
                  : palette.fieldFill,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: pinned ? palette.accent : palette.border,
              ),
            ),
            child: Row(
              spacing: 10.w,
              children: [
                Icon(
                  SolarIconsBold.mapPointWave,
                  size: 20.r,
                  color: pinned ? palette.accent : palette.primary,
                ),
                Expanded(
                  child: Text(
                    pinned ? strings.locationPinned : strings.pinCurrentLocation,
                    style: AppTextStyles.caption(context).copyWith(
                      fontWeight: FontWeight.w700,
                      color: pinned ? palette.accent : palette.text,
                    ),
                  ),
                ),
                if (_busy)
                  SizedBox(
                    width: 16.r,
                    height: 16.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
          ),
        );
      },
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
