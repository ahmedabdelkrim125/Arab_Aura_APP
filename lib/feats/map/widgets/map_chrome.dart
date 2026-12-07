import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';

import '../../home/shell/home_colors.dart';
import '../data/location_service.dart';

/// Round floating button (recenter, back, etc.) with the soft shadow used in
/// ride-hailing maps.
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.loading = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final button = Material(
      color: palette.card,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 46.r,
          height: 46.r,
          child: Center(
            child: loading
                ? SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: palette.brand,
                    ),
                  )
                : Icon(icon, size: 22.r, color: palette.text),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

/// Pill floating at the top of the map: status dot + label + optional switch.
class MapStatusPill extends StatelessWidget {
  const MapStatusPill({
    super.key,
    required this.label,
    required this.active,
    this.trailing,
  });

  final String label;
  final bool active;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      padding: EdgeInsetsDirectional.only(
        start: 14.w,
        end: trailing == null ? 14.w : 6.w,
        top: 4.h,
        bottom: 4.h,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8.w,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 10.r,
            height: 10.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? palette.accent : palette.textSecondary,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.fieldLabel(context)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Bottom panel with a grab handle; content is whatever the page passes in.
class MapBottomPanel extends StatelessWidget {
  const MapBottomPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 18.h),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26.r)),
        border: Border(top: BorderSide(color: palette.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 12.h),
              decoration: BoxDecoration(
                color: palette.border,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.5,
            ),
            child: SingleChildScrollView(child: child),
          ),
        ],
      ),
    );
  }
}

/// Banner shown on top of the map when GPS is off or permission is missing.
class LocationAccessBanner extends StatelessWidget {
  const LocationAccessBanner({
    super.key,
    required this.access,
    required this.onRetry,
    required this.onOpenSettings,
  });

  final LocationAccess access;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final disabled = access == LocationAccess.serviceDisabled;
    final forever = access == LocationAccess.deniedForever;
    final needsSettings = disabled || forever;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        spacing: 12.w,
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: palette.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              SolarIconsBold.mapPointWave,
              color: palette.error,
              size: 22.r,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2.h,
              children: [
                Text(
                  disabled
                      ? strings.locationDisabledTitle
                      : strings.locationDeniedTitle,
                  style: AppTextStyles.fieldLabel(context),
                ),
                Text(
                  disabled
                      ? strings.locationDisabledBody
                      : strings.locationDeniedBody,
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 104.w,
            child: AppButton(
              label: needsSettings
                  ? strings.openSettings
                  : strings.allowLocation,
              onPressed: needsSettings ? onOpenSettings : onRetry,
              height: 40.h,
              radius: 12.r,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
              textStyle: AppTextStyles.caption(context)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
