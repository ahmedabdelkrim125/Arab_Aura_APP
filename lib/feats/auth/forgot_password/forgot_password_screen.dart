import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:arab_ora_app/core/widgets/fade_slide_in.dart';
import '../data/repo/auth_repo.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/choice_group.dart';
import '../widgets/password_fields.dart';

enum _RecoveryStep { requestOtp, verifyOtp, resetPassword }

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _otp = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  String _method = 'email';
  _RecoveryStep _step = _RecoveryStep.requestOtp;
  bool _loading = false;

  @override
  void dispose() {
    _identifier.dispose();
    _otp.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() => _loading = true);
    final result = await getIt<AuthRepo>().forgotPassword(
      identifier: _identifier.text,
      method: _method,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    final strings = AppStrings.of(context);
    result.fold(
      (failure) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(failure),
        title: FailureMessage.title(strings, failure),
        message: FailureMessage.message(strings, failure),
      ),
      (msg) {
        AppSnackBar.success(
          context,
          strings.otpSentSuccess,
          msg.isNotEmpty ? msg : strings.otpSentSuccess,
        );
        setState(() => _step = _RecoveryStep.verifyOtp);
      },
    );
  }

  Future<void> _verifyOtp() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() => _loading = true);
    final result = await getIt<AuthRepo>().verifyOtp(
      identifier: _identifier.text,
      otpCode: _otp.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    final strings = AppStrings.of(context);
    result.fold(
      (failure) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(failure),
        title: FailureMessage.title(strings, failure),
        message: FailureMessage.message(strings, failure),
      ),
      (_) => setState(() => _step = _RecoveryStep.resetPassword),
    );
  }

  Future<void> _resetPassword() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() => _loading = true);
    final result = await getIt<AuthRepo>().resetPassword(
      identifier: _identifier.text,
      otpCode: _otp.text,
      newPassword: _password.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    final strings = AppStrings.of(context);
    result.fold(
      (failure) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(failure),
        title: FailureMessage.title(strings, failure),
        message: FailureMessage.message(strings, failure),
      ),
      (_) {
        AppSnackBar.success(
          context,
          strings.passwordResetSuccess,
          strings.loginSubtitle,
        );
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final palette = context.colors;

    return AuthScaffold(
      showBack: true,
      children: [
        SizedBox(height: 12.h),
        FadeSlideIn(
          child: AuthHeader(
            titleStart: strings.forgotPasswordTitle,
            titleEnd: '',
            subtitle: strings.forgotPasswordSubtitle,
          ),
        ),
        SizedBox(height: 24.h),
        FadeSlideIn(
          index: 1,
          child: Form(
            key: _formKey,
            child: switch (_step) {
              _RecoveryStep.requestOtp => Column(
                spacing: 14.h,
                children: [
                  ChoiceGroup<String>(
                    label: strings.paymentMethodLabel,
                    values: const ['email', 'whatsapp'],
                    selected: _method,
                    labelOf: (v) => v == 'email'
                        ? strings.sendViaEmail
                        : strings.sendViaWhatsapp,
                    onChanged: (v) => setState(() => _method = v),
                  ),
                  AppTextField(
                    controller: _identifier,
                    hint: _method == 'email' ? strings.email : strings.phone,
                    prefixIcon: _method == 'email'
                        ? SolarIconsOutline.letter
                        : SolarIconsOutline.phone,
                    keyboardType: _method == 'email'
                        ? TextInputType.emailAddress
                        : TextInputType.phone,
                    validator: _method == 'email'
                        ? Validators.email(strings)
                        : Validators.phone(strings),
                  ),
                  SizedBox(height: 8.h),
                  AppButton(
                    label: strings.sendOtp,
                    isLoading: _loading,
                    onPressed: _sendOtp,
                    height: 56.h,
                    radius: 18.r,
                  ),
                ],
              ),
              _RecoveryStep.verifyOtp => Column(
                spacing: 14.h,
                children: [
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Text(
                      '${strings.verifyOtpTitle}: ${_identifier.text}',
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                  AppTextField(
                    controller: _otp,
                    hint: strings.otpCodeLabel,
                    prefixIcon: SolarIconsOutline.shieldCheck,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: Validators.notEmpty(strings),
                  ),
                  SizedBox(height: 8.h),
                  AppButton(
                    label: strings.verifyCodeButton,
                    isLoading: _loading,
                    onPressed: _verifyOtp,
                    height: 56.h,
                    radius: 18.r,
                  ),
                ],
              ),
              _RecoveryStep.resetPassword => Column(
                spacing: 14.h,
                children: [
                  PasswordFields(password: _password, confirm: _confirm),
                  SizedBox(height: 8.h),
                  AppButton(
                    label: strings.resetPasswordButton,
                    isLoading: _loading,
                    onPressed: _resetPassword,
                    height: 56.h,
                    radius: 18.r,
                  ),
                ],
              ),
            },
          ),
        ),
        SizedBox(height: 24.h),
      ],
    );
  }
}
