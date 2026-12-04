import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../home/shell/home_colors.dart';
import '../data/repo/driver_repo.dart';

class DriverMapPage extends StatefulWidget {
  const DriverMapPage({super.key});

  @override
  State<DriverMapPage> createState() => _DriverMapPageState();
}

class _DriverMapPageState extends State<DriverMapPage> {
  final _lat = TextEditingController(text: '30.0074');
  final _lng = TextEditingController(text: '30.9733');
  bool _isOnline = true;
  bool _saving = false;

  static const _presets = [
    (
      nameAr: '6 أكتوبر - الحصري',
      nameEn: '6th October',
      lat: 29.9723,
      lng: 30.9412,
    ),
    (nameAr: 'الشيخ زايد', nameEn: 'Sheikh Zayed', lat: 30.0074, lng: 30.9733),
    (
      nameAr: 'شبين الكوم - المنوفية',
      nameEn: 'Shebin El-Kom',
      lat: 30.5611,
      lng: 31.0125,
    ),
  ];

  @override
  void dispose() {
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  Future<void> _updateGps() async {
    final lat = double.tryParse(_lat.text.trim()) ?? 30.0074;
    final lng = double.tryParse(_lng.text.trim()) ?? 30.9733;
    setState(() => _saving = true);
    final res = await getIt<DriverRepo>().updateLocation(
      lat: lat,
      lng: lng,
      isOnline: _isOnline,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) => AppSnackBar.success(context, strings.updateGpsLocation, msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16.h,
          children: [
            Text(
              strings.navMap,
              style: AppTextStyles.authTitle(context).copyWith(fontSize: 26.sp),
            ),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: [
                  Icon(
                    SolarIconsBold.mapPointWave,
                    color: _isOnline ? palette.accent : palette.textSecondary,
                    size: 28.r,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      _isOnline ? strings.driverOnline : strings.driverOffline,
                      style: AppTextStyles.fieldLabel(context),
                    ),
                  ),
                  Switch(
                    value: _isOnline,
                    onChanged: (v) {
                      setState(() => _isOnline = v);
                      _updateGps();
                    },
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                for (final p in _presets)
                  ActionChip(
                    avatar: const Icon(SolarIconsOutline.mapPoint, size: 16),
                    label: Text(strings.isArabic ? p.nameAr : p.nameEn),
                    onPressed: () {
                      _lat.text = p.lat.toString();
                      _lng.text = p.lng.toString();
                      _updateGps();
                    },
                  ),
              ],
            ),
            Row(
              spacing: 12.w,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _lat,
                    hint: 'Latitude',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
                Expanded(
                  child: AppTextField(
                    controller: _lng,
                    hint: 'Longitude',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                ),
              ],
            ),
            AppButton(
              label: strings.updateGpsLocation,
              isLoading: _saving,
              onPressed: _updateGps,
              height: 52.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
          ],
        ),
      ),
    );
  }
}
