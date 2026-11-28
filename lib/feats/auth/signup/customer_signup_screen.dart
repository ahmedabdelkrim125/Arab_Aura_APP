import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../data/logic/auth_cubit.dart';
import '../widgets/auth_footer_link.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_state_listener.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/email_field.dart';
import '../widgets/password_fields.dart';
import '../widgets/phone_field.dart';
import '../widgets/terms_checkbox.dart';

class CustomerSignupScreen extends StatefulWidget {
  const CustomerSignupScreen({super.key});

  @override
  State<CustomerSignupScreen> createState() => _CustomerSignupScreenState();
}

class _CustomerSignupScreenState extends State<CustomerSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().register(
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _password.text,
      role: ApiRoles.customer,
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return AuthStateListener(
      child: AuthScaffold(
        showBack: true,
        children: [
          SizedBox(height: 8.h),
          AuthHeader(
            titleStart: strings.customerTitleStart,
            titleEnd: strings.customerTitleEnd,
            subtitle: strings.customerSubtitle,
          ),
          SizedBox(height: 24.h),
          Form(
            key: _formKey,
            child: Column(
              spacing: 12.h,
              children: [
                AppTextField(
                  controller: _name,
                  hint: strings.fullName,
                  prefixIcon: SolarIconsOutline.user,
                  autofillHints: const [AutofillHints.name],
                  validator: Validators.notEmpty(strings),
                ),
                EmailField(controller: _email),
                PhoneField(controller: _phone),
                PasswordFields(password: _password, confirm: _confirm),
                TermsCheckbox(requiredMessage: strings.termsRequired),
              ],
            ),
          ),
          SizedBox(height: 20.h),
          AuthSubmitButton(
            label: strings.createAccountButton,
            onPressed: _submit,
          ),
          SizedBox(height: 16.h),
          AuthFooterLink(
            text: strings.haveAccount,
            linkText: strings.login,
            onTap: _goToLogin,
          ),
          SizedBox(height: 24.h),
        ],
      ),
    );
  }
}
