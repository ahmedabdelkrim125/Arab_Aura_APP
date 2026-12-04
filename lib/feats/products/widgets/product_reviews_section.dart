import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../home/shell/home_colors.dart';
import '../data/models/product_review_model.dart';
import '../data/repo/products_repo.dart';

class ProductReviewsSection extends StatefulWidget {
  final String productId;
  final List<String> sizes;

  const ProductReviewsSection({
    super.key,
    required this.productId,
    required this.sizes,
  });

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  bool _loading = true;
  List<ProductReviewModel> _reviews = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.productId.isEmpty) {
      setState(() => _loading = false);
      return;
    }
    final res = await getIt<ProductsRepo>().getReviews(widget.productId);
    if (!mounted) return;
    res.fold(
      (_) => setState(() => _loading = false),
      (list) => setState(() {
        _loading = false;
        _reviews = list;
      }),
    );
  }

  Future<void> _openAddReview() async {
    final added = await _AddReviewSheet.show(
      context,
      productId: widget.productId,
      sizes: widget.sizes,
    );
    if (added != null && mounted) {
      setState(() => _reviews = [added, ..._reviews]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              strings.reviewsTitle,
              style: AppTextStyles.cardTitle(
                context,
              ).copyWith(fontSize: 16.sp, fontWeight: FontWeight.w700),
            ),
            GestureDetector(
              onTap: _openAddReview,
              child: Text(
                strings.addReview,
                style: AppTextStyles.link(context),
              ),
            ),
          ],
        ),
        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: palette.border),
            ),
            child: Text(
              strings.noReviewsYet,
              style: AppTextStyles.cardDescription(context),
            ),
          )
        else
          for (final r in _reviews.take(5))
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(14.r),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: palette.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6.h,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        r.userName,
                        style: AppTextStyles.fieldLabel(context),
                      ),
                      Row(
                        spacing: 2.w,
                        children: [
                          for (var i = 0; i < r.rating; i++)
                            Icon(
                              SolarIconsBold.star,
                              size: 14.r,
                              color: const Color(0xFFF5A623),
                            ),
                        ],
                      ),
                    ],
                  ),
                  if (r.comment.isNotEmpty)
                    Text(
                      r.comment,
                      style: AppTextStyles.cardDescription(context),
                    ),
                  if (r.sizeBought.isNotEmpty)
                    Text(
                      '${strings.sizeLabel}: ${r.sizeBought}',
                      style: AppTextStyles.caption(
                        context,
                      ).copyWith(fontSize: 11.sp),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

class _AddReviewSheet extends StatefulWidget {
  final String productId;
  final List<String> sizes;

  const _AddReviewSheet({required this.productId, required this.sizes});

  static Future<ProductReviewModel?> show(
    BuildContext context, {
    required String productId,
    required List<String> sizes,
  }) {
    return showModalBottomSheet<ProductReviewModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddReviewSheet(productId: productId, sizes: sizes),
    );
  }

  @override
  State<_AddReviewSheet> createState() => _AddReviewSheetState();
}

class _AddReviewSheetState extends State<_AddReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _comment = TextEditingController();
  int _rating = 5;
  late String _size = widget.sizes.isNotEmpty ? widget.sizes.first : 'L';
  bool _saving = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final res = await getIt<ProductsRepo>().addReview(
      widget.productId,
      rating: _rating,
      comment: _comment.text,
      sizeBought: _size,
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
      (review) {
        AppSnackBar.success(context, strings.reviewAdded, review.comment);
        Navigator.of(context).pop(review);
      },
    );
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
        child: Form(
          key: _formKey,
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
              Text(strings.addReview, style: AppTextStyles.cardTitle(context)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8.w,
                children: [
                  for (var s = 1; s <= 5; s++)
                    IconButton(
                      onPressed: () => setState(() => _rating = s),
                      icon: Icon(
                        s <= _rating
                            ? SolarIconsBold.star
                            : SolarIconsOutline.star,
                        color: const Color(0xFFF5A623),
                        size: 30.r,
                      ),
                    ),
                ],
              ),
              if (widget.sizes.isNotEmpty)
                Wrap(
                  spacing: 8.w,
                  children: [
                    for (final sz in widget.sizes)
                      ChoiceChip(
                        label: Text(sz),
                        selected: _size == sz,
                        onSelected: (_) => setState(() => _size = sz),
                      ),
                  ],
                ),
              AppTextField(
                controller: _comment,
                hint: strings.reviewCommentHint,
                maxLines: 3,
                validator: Validators.notEmpty(strings),
              ),
              AppButton(
                label: strings.submitReview,
                isLoading: _saving,
                onPressed: _submit,
                height: 52.h,
                backgroundColor: palette.brand,
                foregroundColor: palette.onBrand,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
