import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repo/auth_repo.dart';
import '../shell/home_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final Future<UserModel?> _user = getIt<AuthRepo>().getSavedUser();

  Future<void> _logout() async {
    await getIt<AuthRepo>().logout();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  String _roleLabel(AppStrings strings, String role) {
    return switch (role) {
      ApiRoles.seller => strings.roleMerchantTitle,
      ApiRoles.driver => strings.roleCourierTitle,
      _ => strings.roleCustomerTitle,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: FutureBuilder<UserModel?>(
          future: _user,
          builder: (context, snapshot) {
            final user = snapshot.data;
            final initial = (user?.name.trim().isNotEmpty ?? false)
                ? user!.name.trim().characters.first
                : '?';

            return Column(
              children: [
                SizedBox(height: 32.h),
                Container(
                  width: 88.r,
                  height: 88.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: palette.primaryGradient,
                  ),
                  child: Text(
                    initial,
                    style: AppTextStyles.authTitle(
                      context,
                    ).copyWith(color: palette.onPrimary),
                  ),
                ),
                SizedBox(height: 16.h),
                Text(user?.name ?? '', style: AppTextStyles.cardTitle(context)),
                SizedBox(height: 4.h),
                Text(
                  user?.email ?? '',
                  style: AppTextStyles.cardDescription(context),
                ),
                if (user != null) ...[
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: palette.brand.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      _roleLabel(strings, user.role),
                      style: AppTextStyles.link(
                        context,
                      ).copyWith(color: palette.brand),
                    ),
                  ),
                ],
                const Spacer(),
                AppButton(
                  label: strings.logout,
                  variant: AppButtonVariant.outlined,
                  trailingIcon: SolarIconsOutline.logout,
                  height: 58.h,
                  radius: 18.r,
                  onPressed: _logout,
                ),
                SizedBox(height: 24.h),
              ],
            );
          },
        ),
      ),
    );
  }
}
