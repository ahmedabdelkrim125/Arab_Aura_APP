import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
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
import '../../auth/widgets/choice_group.dart';
import '../../home/shell/home_colors.dart';
import '../../products/data/models/product_model.dart';
import '../../products/widgets/product_image.dart';
import '../data/models/ai_models.dart';
import '../data/repo/ai_repo.dart';

class AiFashionStudioSheet extends StatefulWidget {
  final ProductModel product;
  final bool initialTryOnMode;

  const AiFashionStudioSheet({
    super.key,
    required this.product,
    this.initialTryOnMode = false,
  });

  static Future<void> show(
    BuildContext context,
    ProductModel product, {
    bool tryOnMode = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          AiFashionStudioSheet(product: product, initialTryOnMode: tryOnMode),
    );
  }

  @override
  State<AiFashionStudioSheet> createState() => _AiFashionStudioSheetState();
}

class _AiFashionStudioSheetState extends State<AiFashionStudioSheet> {
  final _height = TextEditingController(text: '175');
  final _weight = TextEditingController(text: '74');
  final _age = TextEditingController(text: '25');

  late bool _tryOnMode = widget.initialTryOnMode;
  String _skinTone = 'wheat';
  String _fitPref = 'regular';
  String? _userPhotoBase64;
  bool _loading = false;

  AiProductInsightsResult? _insights;
  AiVirtualTryOnResult? _tryOn;

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    _age.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 80,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() {
      _userPhotoBase64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    });
  }

  Future<void> _run() async {
    if (_loading) return;
    FocusScope.of(context).unfocus();
    final h = int.tryParse(_height.text.trim()) ?? 175;
    final w = int.tryParse(_weight.text.trim()) ?? 74;
    final a = int.tryParse(_age.text.trim()) ?? 25;
    final strings = AppStrings.of(context);

    setState(() => _loading = true);
    if (_tryOnMode) {
      final res = await getIt<AiRepo>().virtualTryOn(
        productTitle: widget.product.title(strings.isArabic),
        category: widget.product.category ?? 'apparel',
        price: widget.product.price,
        productImage: widget.product.imageUrl ?? '',
        height: h,
        weight: w,
        skinTone: _skinTone,
        fitPreference: _fitPref,
        userPhotoBase64: _userPhotoBase64,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      res.fold(
        (f) => AppSnackBar.show(
          context,
          type: FailureMessage.snackType(f),
          title: FailureMessage.title(strings, f),
          message: FailureMessage.message(strings, f),
        ),
        (data) => setState(() => _tryOn = data),
      );
    } else {
      final res = await getIt<AiRepo>().getProductInsights(
        productTitle: widget.product.title(strings.isArabic),
        category: widget.product.category,
        price: widget.product.price,
        material: widget.product.material,
        height: h,
        weight: w,
        age: a,
        skinTone: _skinTone,
        fitPreference: _fitPref,
      );
      if (!mounted) return;
      setState(() => _loading = false);
      res.fold(
        (f) => AppSnackBar.show(
          context,
          type: FailureMessage.snackType(f),
          title: FailureMessage.title(strings, f),
          message: FailureMessage.message(strings, f),
        ),
        (data) => setState(() => _insights = data),
      );
    }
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16.h,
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
            Row(
              spacing: 10.w,
              children: [
                Icon(SolarIconsBold.magicStick_3, color: palette.accent),
                Expanded(
                  child: Text(
                    strings.aiStudioTitle,
                    style: AppTextStyles.cardTitle(context),
                  ),
                ),
              ],
            ),
            ChoiceGroup<bool>(
              label: '',
              values: const [false, true],
              selected: _tryOnMode,
              labelOf: (v) =>
                  v ? strings.aiTryOnButton : strings.aiInsightsButton,
              onChanged: (v) => setState(() => _tryOnMode = v),
            ),
            Row(
              spacing: 10.w,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _height,
                    hint: strings.heightCm,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                Expanded(
                  child: AppTextField(
                    controller: _weight,
                    hint: strings.weightKg,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                ),
                if (!_tryOnMode)
                  Expanded(
                    child: AppTextField(
                      controller: _age,
                      hint: strings.ageYears,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                  ),
              ],
            ),
            ChoiceGroup<String>(
              label: strings.skinToneLabel,
              values: const ['fair', 'wheat', 'bronze', 'dark'],
              selected: _skinTone,
              labelOf: (v) => switch (v) {
                'fair' => strings.isArabic ? 'فاتحة' : 'Fair',
                'wheat' => strings.isArabic ? 'قمحية' : 'Wheat',
                'bronze' => strings.isArabic ? 'خمرية' : 'Bronze',
                _ => strings.isArabic ? 'داكنة' : 'Dark',
              },
              onChanged: (v) => setState(() => _skinTone = v),
            ),
            ChoiceGroup<String>(
              label: strings.fitPrefLabel,
              values: const ['slim', 'regular', 'wide'],
              selected: _fitPref,
              labelOf: (v) => switch (v) {
                'slim' => strings.isArabic ? 'سليم' : 'Slim',
                'wide' => strings.isArabic ? 'أوفر سايز' : 'Wide',
                _ => strings.isArabic ? 'قياسي' : 'Regular',
              },
              onChanged: (v) => setState(() => _fitPref = v),
            ),
            if (_tryOnMode)
              OutlinedButton.icon(
                onPressed: _pickPhoto,
                icon: Icon(
                  _userPhotoBase64 == null
                      ? SolarIconsOutline.cameraAdd
                      : SolarIconsBold.checkCircle,
                ),
                label: Text(
                  _userPhotoBase64 == null
                      ? (strings.isArabic
                            ? 'أضف صورتك الشخصية (اختياري)'
                            : 'Add your photo (optional)')
                      : strings.photoPicked,
                ),
              ),
            AppButton(
              label: _tryOnMode ? strings.tryOnNow : strings.analyzeNow,
              isLoading: _loading,
              onPressed: _run,
              height: 52.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
            if (!_tryOnMode && _insights != null)
              _InsightsResultCard(result: _insights!),
            if (_tryOnMode && _tryOn != null) _TryOnResultCard(result: _tryOn!),
          ],
        ),
      ),
    );
  }
}

class _InsightsResultCard extends StatelessWidget {
  final AiProductInsightsResult result;

  const _InsightsResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10.h,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.recommendedSize,
                style: AppTextStyles.fieldLabel(context),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: palette.primaryGradient,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  result.recommendedSize,
                  style: AppTextStyles.fieldLabel(
                    context,
                  ).copyWith(color: palette.onPrimary),
                ),
              ),
            ],
          ),
          if (result.fitAdvice.isNotEmpty)
            Text(
              result.fitAdvice,
              style: AppTextStyles.cardDescription(context),
            ),
          if (result.skinToneAdvice.isNotEmpty) ...[
            Text(
              strings.stylingTipsTitle,
              style: AppTextStyles.fieldLabel(context),
            ),
            Text(
              result.skinToneAdvice,
              style: AppTextStyles.cardDescription(context),
            ),
          ],
          for (final item in result.recommendedOutfit)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6.w,
              children: [
                Icon(SolarIconsBold.star, size: 14.r, color: palette.accent),
                Expanded(
                  child: Text(item, style: AppTextStyles.caption(context)),
                ),
              ],
            ),
          if (result.washCare.isNotEmpty) ...[
            Text(
              strings.fabricCareTitle,
              style: AppTextStyles.fieldLabel(context),
            ),
            Text(
              '• ${result.washCare}\n• ${result.ironCare}',
              style: AppTextStyles.caption(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _TryOnResultCard extends StatelessWidget {
  final AiVirtualTryOnResult result;

  const _TryOnResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12.h,
        children: [
          Row(
            spacing: 12.w,
            children: [
              if (result.fittedImageUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14.r),
                  child: SizedBox(
                    width: 76.w,
                    height: 96.h,
                    child: ProductImage(url: result.fittedImageUrl),
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4.h,
                  children: [
                    Text(
                      '${strings.recommendedSize}: ${result.recommendedSize} (${result.fitScore})',
                      style: AppTextStyles.cardTitle(
                        context,
                      ).copyWith(fontSize: 16.sp, color: palette.brand),
                    ),
                    if (result.bmi.isNotEmpty)
                      Text(
                        'BMI ${result.bmi} • ${result.bmiCategory}',
                        style: AppTextStyles.caption(context),
                      ),
                    if (result.toneVerdictAr.isNotEmpty)
                      Text(
                        result.toneVerdictAr,
                        style: AppTextStyles.cardDescription(context),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (result.completeOutfitLook.isNotEmpty) ...[
            Text(
              strings.completeLookTitle,
              style: AppTextStyles.fieldLabel(context),
            ),
            for (final piece in result.completeOutfitLook)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      piece.title,
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                  Text(
                    strings.priceLabel(piece.price),
                    style: AppTextStyles.fieldLabel(
                      context,
                    ).copyWith(color: palette.brand),
                  ),
                ],
              ),
          ],
        ],
      ),
    );
  }
}
