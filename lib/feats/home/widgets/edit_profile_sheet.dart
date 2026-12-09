import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repo/auth_repo.dart';
import '../../auth/widgets/phone_field.dart';
import '../shell/home_colors.dart';

class EditProfileSheet extends StatefulWidget {
  final UserModel user;

  const EditProfileSheet({super.key, required this.user});

  static Future<UserModel?> show(BuildContext context, UserModel user) {
    return showModalBottomSheet<UserModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProfileSheet(user: user),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _avatar = TextEditingController(text: widget.user.avatar);
  late final _instagram = TextEditingController(
    text: widget.user.socialLinks['instagram'] ?? '',
  );
  late final _facebook = TextEditingController(
    text: widget.user.socialLinks['facebook'] ?? '',
  );
  final _newPassword = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _avatar.dispose();
    _instagram.dispose();
    _facebook.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    final links = Map<String, String>.from(widget.user.socialLinks)
      ..remove('instagram')
      ..remove('facebook');
    if (_instagram.text.trim().isNotEmpty) {
      links['instagram'] = _instagram.text.trim();
    }
    if (_facebook.text.trim().isNotEmpty) {
      links['facebook'] = _facebook.text.trim();
    }

    final result = await getIt<AuthRepo>().updateProfile(
      name: _name.text,
      phone: _phone.text,
      avatar: _avatar.text.trim(),
      newPassword: _newPassword.text,
      socialLinks: links,
    );
    if (!mounted) return;
    setState(() => _saving = false);

    final strings = AppStrings.of(context);
    result.fold(
      (failure) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(failure),
        title: FailureMessage.title(strings, failure),
        message: FailureMessage.message(strings, failure),
      ),
      (updated) {
        AppSnackBar.success(context, strings.profileUpdated, updated.name);
        Navigator.of(context).pop(updated);
      },
    );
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
            spacing: 14.h,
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
              Text(
                strings.editProfile,
                style: AppTextStyles.cardTitle(context),
              ),
              AppTextField(
                controller: _name,
                hint: strings.fullName,
                prefixIcon: SolarIconsOutline.user,
                validator: Validators.notEmpty(strings),
              ),
              PhoneField(controller: _phone),
              AppTextField(
                controller: _avatar,
                hint: strings.avatarUrlHint,
                prefixIcon: SolarIconsOutline.gallery,
                keyboardType: TextInputType.url,
              ),
              AppTextField(
                controller: _newPassword,
                hint:
                    '${strings.newPassword} (${strings.isArabic ? 'اختياري' : 'optional'})',
                prefixIcon: SolarIconsOutline.lock,
                isPassword: true,
              ),
              AppTextField(
                controller: _instagram,
                hint: strings.instagramUrl,
                prefixIcon: SolarIconsOutline.link,
                keyboardType: TextInputType.url,
              ),
              AppTextField(
                controller: _facebook,
                hint: strings.facebookUrl,
                prefixIcon: SolarIconsOutline.link,
                keyboardType: TextInputType.url,
                textInputAction: TextInputAction.done,
              ),
              SizedBox(height: 4.h),
              AppButton(
                label: strings.saveChanges,
                isLoading: _saving,
                onPressed: _save,
                height: 54.h,
                backgroundColor: palette.brand,
                foregroundColor: palette.onBrand,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
