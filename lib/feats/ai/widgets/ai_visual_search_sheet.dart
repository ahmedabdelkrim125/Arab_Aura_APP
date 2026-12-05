import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import '../../home/shell/home_colors.dart';
import '../../products/widgets/product_image.dart';
import '../data/models/ai_models.dart';
import '../data/repo/ai_repo.dart';

class AiVisualSearchSheet extends StatefulWidget {
  const AiVisualSearchSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AiVisualSearchSheet(),
    );
  }

  @override
  State<AiVisualSearchSheet> createState() => _AiVisualSearchSheetState();
}

class _AiVisualSearchSheetState extends State<AiVisualSearchSheet> {
  bool _loading = false;
  AiRecognizeResult? _result;

  Future<void> _pickAndSearch(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: source,
      maxWidth: 900,
      imageQuality: 80,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    final b64 = 'data:image/jpeg;base64,${base64Encode(bytes)}';

    setState(() => _loading = true);
    final res = await getIt<AiRepo>().recognizeObject(imageBase64: b64);
    if (!mounted) return;
    setState(() => _loading = false);

    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (data) => setState(() => _result = data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 28.h),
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
                Icon(SolarIconsBold.camera, color: palette.accent),
                Expanded(
                  child: Text(
                    strings.aiVisualSearch,
                    style: AppTextStyles.cardTitle(context),
                  ),
                ),
              ],
            ),
            Text(
              strings.aiVisualSearchHint,
              style: AppTextStyles.cardDescription(context),
            ),
            Row(
              spacing: 12.w,
              children: [
                Expanded(
                  child: AppButton(
                    label: strings.takePhoto,
                    leading: const Icon(SolarIconsOutline.camera, size: 20),
                    isLoading: _loading,
                    onPressed: () => _pickAndSearch(ImageSource.camera),
                    height: 50.h,
                    backgroundColor: palette.brand,
                    foregroundColor: palette.onBrand,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: strings.chooseFromGallery,
                    variant: AppButtonVariant.outlined,
                    leading: const Icon(SolarIconsOutline.gallery, size: 20),
                    onPressed: _loading
                        ? null
                        : () => _pickAndSearch(ImageSource.gallery),
                    height: 50.h,
                  ),
                ),
              ],
            ),
            if (_result != null) ...[
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8.h,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _result!.objectName,
                            style: AppTextStyles.cardTitle(
                              context,
                            ).copyWith(fontSize: 16.sp),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: palette.accent.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Text(
                            _result!.confidencePercent,
                            style: AppTextStyles.caption(context).copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${_result!.category} • ${_result!.inferenceTimeMs} ms',
                      style: AppTextStyles.caption(context),
                    ),
                    if (_result!.detectedLabels.isNotEmpty)
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          for (final label in _result!.detectedLabels)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: palette.fieldFill,
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Text(
                                label,
                                style: AppTextStyles.caption(
                                  context,
                                ).copyWith(fontSize: 11.sp),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
              for (final p in _result!.relatedProducts)
                InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.productDetails, arguments: p);
                  },
                  child: Container(
                    padding: EdgeInsets.all(10.r),
                    decoration: BoxDecoration(
                      color: palette.card,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      spacing: 12.w,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10.r),
                          child: SizedBox(
                            width: 56.r,
                            height: 64.r,
                            child: ProductImage(url: p.imageUrl),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4.h,
                            children: [
                              Text(
                                p.title(strings.isArabic),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.fieldLabel(context),
                              ),
                              Text(
                                strings.priceLabel(p.price),
                                style: AppTextStyles.fieldLabel(
                                  context,
                                ).copyWith(color: palette.brand),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
