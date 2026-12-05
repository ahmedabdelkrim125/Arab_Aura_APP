import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import '../../admin/data/logic/admin_role_play_controller.dart';
import '../data/logic/auth_cubit.dart';
import '../data/logic/auth_state.dart';
import '../data/models/user_model.dart';

class AuthStateListener extends StatelessWidget {
  final Widget child;
  final ValueChanged<UserModel>? onSuccess;

  const AuthStateListener({super.key, required this.child, this.onSuccess});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        final strings = AppStrings.of(context);

        if (state is AuthSuccess) {
          getIt<AdminRolePlayController>().syncFromSession();
          final isLogin = state.action == AuthAction.login;
          AppSnackBar.success(
            context,
            isLogin ? strings.loginSuccessTitle : strings.registerSuccessTitle,
            isLogin
                ? strings.welcomeBackUser(state.user.firstName)
                : strings.welcomeNewUser(state.user.firstName),
          );
          if (onSuccess != null) {
            onSuccess!(state.user);
          } else {
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.homeForRole(state.user.role),
              (route) => false,
            );
          }
        } else if (state is AuthFailure) {
          AppSnackBar.show(
            context,
            type: FailureMessage.snackType(state.failure),
            title: FailureMessage.title(strings, state.failure),
            message: FailureMessage.message(strings, state.failure),
          );
        }
      },
      child: child,
    );
  }
}
