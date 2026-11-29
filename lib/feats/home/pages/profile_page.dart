import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/theme/theme_cubit.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/language_toggle_button.dart';
import 'package:arab_ora_app/core/widgets/theme_toggle_button.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repo/auth_repo.dart';
import '../shell/home_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = getIt<AuthRepo>();
    // Show what we have on the device right away...
    final saved = await repo.getSavedUser();
    if (!mounted) return;
    setState(() => _user = saved);
    // ...then refresh from /auth/me (also fills fields the login omitted).
    final fresh = await repo.refreshSavedUser();
    if (!mounted || fresh == null) return;
    setState(() => _user = fresh);
  }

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
    final user = _user;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final initial = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim().characters.first
        : '?';

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 32.h),
            Center(
              child: Column(
                children: [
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
                  Text(
                    user?.name ?? '',
                    style: AppTextStyles.cardTitle(context),
                  ),
                  if (user != null) ...[
                    SizedBox(height: 10.h),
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
                ],
              ),
            ),
            if (user != null) ...[
              SizedBox(height: 28.h),
              _SectionLabel(strings.accountInfo),
              SizedBox(height: 10.h),
              _Card(
                children: [
                  if (user.username.isNotEmpty)
                    _InfoRow(
                      icon: SolarIconsOutline.hashtag,
                      label: strings.usernameLabel,
                      value: user.username,
                    ),
                  if (user.email.isNotEmpty)
                    _InfoRow(
                      icon: SolarIconsOutline.letter,
                      label: strings.email,
                      value: user.email,
                    ),
                  if (user.phone.isNotEmpty)
                    _InfoRow(
                      icon: SolarIconsOutline.phone,
                      label: strings.phone,
                      value: user.phone,
                    ),
                ],
              ),
            ],
            SizedBox(height: 24.h),
            _SectionLabel(strings.settingsTitle),
            SizedBox(height: 10.h),
            _Card(
              children: [
                _SettingRow(
                  title: strings.appearance,
                  subtitle: isDark ? strings.darkMode : strings.lightMode,
                  control: const ThemeToggleButton(),
                ),
                _SettingRow(
                  title: strings.languageLabel,
                  subtitle: strings.isArabic ? strings.arabic : strings.english,
                  control: const LanguageToggleButton(),
                ),
              ],
            ),
            SizedBox(height: 32.h),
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
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.cardTitle(
        context,
      ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
    );
  }
}

/// Rounded surface that lays its rows out with dividers in between.
class _Card extends StatelessWidget {
  final List<Widget> children;

  const _Card({required this.children});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, color: palette.border),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: Row(
        spacing: 14.w,
        children: [
          Icon(icon, size: 22.r, color: palette.textSecondary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.h,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
                Text(
                  value,
                  style: AppTextStyles.fieldText(
                    context,
                  ).copyWith(fontSize: 14.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget control;

  const _SettingRow({
    required this.title,
    required this.subtitle,
    required this.control,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Row(
        spacing: 14.w,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.h,
              children: [
                Text(title, style: AppTextStyles.fieldLabel(context)),
                Text(
                  subtitle,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
              ],
            ),
          ),
          control,
        ],
      ),
    );
  }
}
