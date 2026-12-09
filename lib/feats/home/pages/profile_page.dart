import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/theme/theme_cubit.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/language_toggle_button.dart';
import 'package:arab_ora_app/core/widgets/theme_toggle_button.dart';
import '../../admin/data/logic/admin_role_play_controller.dart';
import '../../auth/data/models/user_model.dart';
import '../../auth/data/repo/auth_repo.dart';
import '../shell/home_colors.dart';
import '../widgets/edit_profile_sheet.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserModel? _user;
  bool _loggingOut = false;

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

  Future<void> _refresh() async {
    final fresh = await getIt<AuthRepo>().refreshSavedUser();
    if (!mounted || fresh == null) return;
    setState(() => _user = fresh);
  }

  Future<void> _openWallet() async {
    await Navigator.of(context).pushNamed(AppRoutes.wallet);
    if (mounted) {
      await _refresh();
    }
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    final navigator = Navigator.of(context, rootNavigator: true);
    await getIt<AuthRepo>().logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
    getIt<AdminRolePlayController>().resetOnLogout();
  }

  Future<void> _editProfile() async {
    final user = _user;
    if (user == null) return;
    final updated = await EditProfileSheet.show(context, user);
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  Future<void> _copyValue(String label, String rawValue) async {
    final cleaned = rawValue.trim();
    if (cleaned.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: cleaned));
    if (!mounted) return;
    final strings = AppStrings.of(context);
    AppSnackBar.success(context, strings.copiedToClipboard, label);
  }

  Future<void> _openSocialLink(String rawUrl) async {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return;
    final normalized =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : 'https://$trimmed';
    final uri = Uri.tryParse(normalized);
    if (uri == null) return;

    var launched = false;
    try {
      launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      launched = false;
    }

    if (!launched && mounted) {
      final strings = AppStrings.of(context);
      AppSnackBar.error(context, strings.snackErrorTitle, normalized);
    }
  }

  String _roleLabel(AppStrings strings, String role) {
    return switch (role) {
      ApiRoles.seller => strings.roleMerchantTitle,
      ApiRoles.collector => strings.roleCollectorTitle,
      ApiRoles.driver => strings.roleCourierTitle,
      ApiRoles.admin => strings.roleAdminTitle,
      _ => strings.roleCustomerTitle,
    };
  }

  String _statusLabel(AppStrings strings, String status) {
    return switch (status.toLowerCase()) {
      'active' => strings.statusActive,
      'suspended' => strings.statusSuspended,
      'pending' => strings.statusPending,
      _ => status,
    };
  }

  String _socialLabel(AppStrings strings, String key) {
    return switch (key.toLowerCase()) {
      'instagram' => strings.instagramLabel,
      'facebook' => strings.facebookLabel,
      _ =>
        key.isEmpty
            ? key
            : '${key[0].toUpperCase()}${key.substring(1).toLowerCase()}',
    };
  }

  String _deviceLabel(String deviceType) {
    return switch (deviceType.toLowerCase()) {
      'android' => 'Android',
      'ios' => 'iOS',
      'web' => 'Web',
      _ => deviceType,
    };
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '\u2066$y-$m-$d\u2069';
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '\u2066$y-$m-$d  $hh:$mm\u2069';
  }

  List<Widget> _buildAccountInfoRows(AppStrings strings, UserModel user) {
    return [
      if (user.username.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.user,
          label: strings.usernameLabel,
          value: user.username,
        ),
      if (user.email.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.letter,
          label: strings.email,
          value: user.email,
          onCopy: () => _copyValue(strings.email, user.email),
        ),
      if (user.phone.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.phone,
          label: strings.phone,
          value: strings.ltrPhone(user.phone),
          onCopy: () => _copyValue(strings.phone, user.phone),
        ),
      if (user.brandName.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.buildings,
          label: strings.storeName,
          value: user.brandName,
        ),
      if (user.nationalId.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.userId,
          label: strings.nationalId,
          value: '\u2066${user.nationalId}\u2069',
          onCopy: () => _copyValue(strings.nationalId, user.nationalId),
        ),
      if (user.birthDate.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.document,
          label: strings.birthDateLabel,
          value: '\u2066${user.birthDate}\u2069',
        ),
    ];
  }

  List<Widget> _buildAccountDetailRows(AppStrings strings, UserModel user) {
    return [
      _InfoRow(
        icon: SolarIconsOutline.shieldCheck,
        label: strings.accountStatusLabel,
        value: _statusLabel(strings, user.status),
      ),
      _InfoRow(
        icon: SolarIconsOutline.document,
        label: strings.profileStatusLabel,
        value: user.profileCompleted
            ? strings.profileComplete
            : strings.profileIncomplete,
      ),
      _InfoRow(
        icon: SolarIconsOutline.lock,
        label: strings.signInMethodLabel,
        value: user.googleId.isNotEmpty
            ? strings.signInGoogle
            : strings.signInEmailPassword,
      ),
      if (user.deviceType.isNotEmpty)
        _InfoRow(
          icon: SolarIconsOutline.smartphone,
          label: strings.deviceTypeLabel,
          value: _deviceLabel(user.deviceType),
        ),
      if (user.role == ApiRoles.driver)
        _InfoRow(
          icon: SolarIconsOutline.delivery,
          label: strings.navDeliveries,
          value: user.isOnline ? strings.driverOnline : strings.driverOffline,
        ),
      if (user.currentLat != null && user.currentLng != null)
        _InfoRow(
          icon: SolarIconsOutline.mapPoint,
          label: strings.driverLocationLabel,
          value:
              '\u2066${user.currentLat!.toStringAsFixed(4)}, ${user.currentLng!.toStringAsFixed(4)}\u2069',
        ),
      if (user.createdAt != null)
        _InfoRow(
          icon: SolarIconsOutline.refresh,
          label: strings.memberSinceLabel,
          value: _formatDate(user.createdAt!),
        ),
      if (user.updatedAt != null)
        _InfoRow(
          icon: SolarIconsOutline.refresh,
          label: strings.lastUpdatedLabel,
          value: _formatDateTime(user.updatedAt!),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final user = _user;
    final isDark = context.watch<ThemeCubit>().state == ThemeMode.dark;
    final accountInfoRows = user == null
        ? const <Widget>[]
        : _buildAccountInfoRows(strings, user);
    final accountDetailRows = user == null
        ? const <Widget>[]
        : _buildAccountDetailRows(strings, user);

    return SafeArea(
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 32.h),
              Center(
                child: Column(
                  children: [
                    _ProfileAvatar(user: user),
                    SizedBox(height: 16.h),
                    Text(
                      user?.name ?? '',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    if (user != null) ...[
                      SizedBox(height: 10.h),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: [
                          _StatusPill(
                            label: _roleLabel(strings, user.role),
                            color: palette.brand,
                          ),
                          _StatusPill(
                            label: _statusLabel(strings, user.status),
                            color: user.status.toLowerCase() == 'suspended'
                                ? palette.error
                                : palette.accent,
                          ),
                          if (user.role == ApiRoles.driver)
                            _StatusPill(
                              label: user.isOnline
                                  ? strings.driverOnline
                                  : strings.driverOffline,
                              color: user.isOnline
                                  ? palette.accent
                                  : palette.textSecondary,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (user != null) ...[
                SizedBox(height: 20.h),
                InkWell(
                  borderRadius: BorderRadius.circular(18.r),
                  onTap: _openWallet,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.r),
                    decoration: BoxDecoration(
                      gradient: palette.primaryGradient,
                      borderRadius: BorderRadius.circular(18.r),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44.r,
                          height: 44.r,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Icon(
                            SolarIconsBold.wallet,
                            color: palette.onPrimary,
                            size: 24.r,
                          ),
                        ),
                        SizedBox(width: 14.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2.h,
                            children: [
                              Text(
                                strings.myWallet,
                                style: AppTextStyles.caption(context).copyWith(
                                  color: palette.onPrimary.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                              ),
                              Text(
                                strings.priceLabel(user.walletBalance),
                                style: AppTextStyles.cardTitle(context).copyWith(
                                  color: palette.onPrimary,
                                  fontSize: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? SolarIconsOutline.arrowLeft
                              : SolarIconsOutline.arrowRight,
                          color: palette.onPrimary,
                          size: 20.r,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SectionLabel(strings.accountInfo),
                    GestureDetector(
                      onTap: _editProfile,
                      child: Row(
                        spacing: 4.w,
                        children: [
                          Icon(
                            SolarIconsOutline.pen,
                            size: 16.r,
                            color: palette.link,
                          ),
                          Text(
                            strings.editProfile,
                            style: AppTextStyles.link(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                if (accountInfoRows.isNotEmpty) _Card(children: accountInfoRows),
                SizedBox(height: 24.h),
                _SectionLabel(strings.socialLinksTitle),
                SizedBox(height: 10.h),
                if (user.socialLinks.isEmpty)
                  _Card(
                    children: [
                      InkWell(
                        onTap: _editProfile,
                        child: _InfoRow(
                          icon: SolarIconsOutline.link,
                          label: strings.socialLinksTitle,
                          value: strings.noSocialLinks,
                        ),
                      ),
                    ],
                  )
                else
                  _SocialLinksBar(
                    links: user.socialLinks,
                    labelFor: (key) => _socialLabel(strings, key),
                    onTapLink: _openSocialLink,
                  ),
                SizedBox(height: 24.h),
                _SectionLabel(strings.accountDetailsTitle),
                SizedBox(height: 10.h),
                _Card(children: accountDetailRows),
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
                    subtitle: strings.isArabic
                        ? strings.arabic
                        : strings.english,
                    control: const LanguageToggleButton(),
                  ),
                ],
              ),
              SizedBox(height: 32.h),
              AppButton(
                label: strings.logout,
                variant: AppButtonVariant.outlined,
                trailingIcon: SolarIconsOutline.logout,
                isLoading: _loggingOut,
                height: 58.h,
                radius: 18.r,
                onPressed: _logout,
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final UserModel? user;

  const _ProfileAvatar({required this.user});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final initial = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name.trim().characters.first
        : '?';
    final avatarUrl = user?.avatar.trim() ?? '';

    final fallback = Container(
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
    );

    if (avatarUrl.isEmpty) return fallback;

    return ClipOval(
      child: SizedBox(
        width: 88.r,
        height: 88.r,
        child: Image.network(
          avatarUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallback,
          loadingBuilder: (_, child, progress) {
            if (progress == null) return child;
            return fallback;
          },
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.link(context).copyWith(color: color),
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
  final VoidCallback? onCopy;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    final content = Padding(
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
          if (onCopy != null)
            Icon(
              SolarIconsOutline.copy,
              size: 18.r,
              color: palette.textSecondary,
            ),
        ],
      ),
    );

    if (onCopy == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(12.r),
      onTap: onCopy,
      child: content,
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

class _SocialLinksBar extends StatelessWidget {
  final Map<String, String> links;
  final String Function(String key) labelFor;
  final ValueChanged<String> onTapLink;

  const _SocialLinksBar({
    required this.links,
    required this.labelFor,
    required this.onTapLink,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Wrap(
        spacing: 12.w,
        runSpacing: 12.h,
        children: [
          for (final entry in links.entries)
            _SocialLogoButton(
              platform: entry.key,
              tooltip: labelFor(entry.key),
              onTap: () => onTapLink(entry.value),
            ),
        ],
      ),
    );
  }
}

class _SocialLogoButton extends StatelessWidget {
  final String platform;
  final String tooltip;
  final VoidCallback onTap;

  const _SocialLogoButton({
    required this.platform,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final key = platform.toLowerCase();

    final Widget badge = switch (key) {
      'instagram' => Container(
        width: 48.r,
        height: 48.r,
        padding: EdgeInsets.all(11.r),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          gradient: const LinearGradient(
            begin: Alignment.bottomLeft,
            end: Alignment.topRight,
            colors: [
              Color(0xFFFEDA75),
              Color(0xFFFA7E1E),
              Color(0xFFD62976),
              Color(0xFF962FBF),
              Color(0xFF4F5BD5),
            ],
          ),
        ),
        child: CustomPaint(painter: _InstagramGlyphPainter()),
      ),
      'facebook' => Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: const Color(0xFF1877F2),
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.facebook, color: Colors.white, size: 30),
      ),
      'tiktok' => Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: palette.border),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.music_note_rounded,
          color: Color(0xFF25F4EE),
          size: 26,
        ),
      ),
      _ => Container(
        width: 48.r,
        height: 48.r,
        decoration: BoxDecoration(
          color: palette.brand.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: Icon(
          SolarIconsOutline.link,
          color: palette.brand,
          size: 24.r,
        ),
      ),
    };

    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: onTap,
          child: badge,
        ),
      ),
    );
  }
}

class _InstagramGlyphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.11;

    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.28),
    );
    canvas.drawRRect(rect, stroke);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.width * 0.23,
      stroke,
    );

    final dot = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(size.width * 0.76, size.height * 0.24),
      size.width * 0.075,
      dot,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
