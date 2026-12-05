import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../widgets/email_field.dart';
import 'google_logo.dart';

class GoogleAuthSheet extends StatefulWidget {
  const GoogleAuthSheet({super.key});

  static Future<({String name, String email})?> show(BuildContext context) {
    return showModalBottomSheet<({String name, String email})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GoogleAuthSheet(),
    );
  }

  @override
  State<GoogleAuthSheet> createState() => _GoogleAuthSheetState();
}

class _GoogleAuthSheetState extends State<GoogleAuthSheet> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(
      context,
    ).pop((name: _name.text.trim(), email: _email.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 24.h + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16.h,
            children: [
              Center(
                child: Container(
                  width: 44.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: palette.border,
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              Row(
                spacing: 12.w,
                children: [
                  GoogleLogo(size: 32.r),
                  Expanded(
                    child: Text(
                      strings.googleContinueTitle,
                      style: AppTextStyles.cardTitle(context),
                    ),
                  ),
                ],
              ),
              Text(
                strings.googleContinueHint,
                style: AppTextStyles.cardDescription(context),
              ),
              AppTextField(
                controller: _name,
                hint: strings.fullName,
                prefixIcon: SolarIconsOutline.user,
                validator: Validators.notEmpty(strings),
              ),
              EmailField(controller: _email),
              AppButton(
                label: strings.continueLabel,
                onPressed: _submit,
                height: 54.h,
                radius: 16.r,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
