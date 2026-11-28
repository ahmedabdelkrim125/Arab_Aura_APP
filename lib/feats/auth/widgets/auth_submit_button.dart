import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';

import '../data/logic/auth_cubit.dart';
import '../data/logic/auth_state.dart';

class AuthSubmitButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthCubit, AuthState, bool>(
      selector: (state) => state is AuthLoading,
      builder: (context, loading) {
        return AppButton(
          label: label,
          trailingIcon: SolarIconsOutline.arrowRight,
          gradient: context.colors.primaryGradient,
          height: 58.h,
          radius: 18.r,
          isLoading: loading,
          onPressed: onPressed,
        );
      },
    );
  }
}
