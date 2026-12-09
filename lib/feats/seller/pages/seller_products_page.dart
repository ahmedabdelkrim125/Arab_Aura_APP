import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/utils/validators.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_checkbox.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../ai/data/repo/ai_repo.dart';
import '../../auth/widgets/choice_group.dart';
import '../../home/shell/home_colors.dart';
import '../../products/data/models/product_model.dart';
import '../../products/widgets/product_image.dart';
import '../data/repo/seller_repo.dart';
import 'widgets/product_import_sheet.dart';

class SellerProductsPage extends StatefulWidget {
  const SellerProductsPage({super.key});

  @override
  State<SellerProductsPage> createState() => _SellerProductsPageState();
}

class _SellerProductsPageState extends State<SellerProductsPage> {
  bool _loading = true;
  Failure? _failure;
  List<ProductModel> _products = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final res = await getIt<SellerRepo>().getProducts();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) => setState(() {
        _loading = false;
        _products = list;
      }),
    );
  }

  Future<void> _openCreateOrEdit([ProductModel? existing]) async {
    final changed = await _ProductFormSheet.show(context, existing: existing);
    if (changed == true && mounted) _load();
  }

  Future<void> _delete(ProductModel p) async {
    final res = await getIt<SellerRepo>().deleteProduct(p.id);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) {
        AppSnackBar.success(
          context,
          strings.deleteProduct,
          p.title(strings.isArabic),
        );
        _load();
      },
    );
  }

  Future<void> _generatePost(ProductModel p) async {
    final strings = AppStrings.of(context);
    final res = await getIt<AiRepo>().generatePost(
      productName: p.title(strings.isArabic),
      price: p.price,
      brandName: p.brandName,
      category: p.category,
    );
    if (!mounted) return;
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (post) {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(strings.generateSocialPost),
            content: SingleChildScrollView(
              child: SelectableText(
                '${post.postDraft}\n\n${post.hashtags.join(' ')}',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${post.postDraft}\n${post.hashtags.join(' ')}',
                    ),
                  );
                  Navigator.pop(ctx);
                  AppSnackBar.success(
                    context,
                    strings.isArabic ? 'تم النسخ' : 'Copied',
                    '',
                  );
                },
                child: Text(strings.isArabic ? 'نسخ' : 'Copy'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(strings.isArabic ? 'إغلاق' : 'Close'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openJsonImport() async {
    final imported = await ProductImportSheet.show(
      context,
      existingTitles: _products.map((p) => p.titleAr ?? '').toSet(),
    );
    if (imported == true && mounted) _load();
  }

  Future<void> _openSocialScrape() async {
    final imported = await _SocialScrapeSheet.show(context);
    if (imported == true && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12.h,
                  children: [
                    Text(
                      strings.navProducts,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp),
                    ),
                    Row(
                      spacing: 10.w,
                      children: [
                        Expanded(
                          child: AppButton(
                            label: strings.addProduct,
                            leading: const Icon(
                              SolarIconsOutline.addSquare,
                              size: 18,
                            ),
                            onPressed: () => _openCreateOrEdit(),
                            height: 46.h,
                            radius: 14.r,
                            backgroundColor: palette.brand,
                            foregroundColor: palette.onBrand,
                            textStyle: AppTextStyles.caption(
                              context,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Expanded(
                          child: AppButton(
                            label: strings.scrapeSocial,
                            variant: AppButtonVariant.outlined,
                            leading: const Icon(
                              SolarIconsOutline.downloadMinimalistic,
                              size: 18,
                            ),
                            onPressed: _openSocialScrape,
                            height: 46.h,
                            radius: 14.r,
                            textStyle: AppTextStyles.caption(
                              context,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    AppButton(
                      label: strings.importJson,
                      variant: AppButtonVariant.outlined,
                      leading: const Icon(Icons.upload_file_rounded, size: 18),
                      onPressed: _openJsonImport,
                      height: 46.h,
                      radius: 14.r,
                      textStyle: AppTextStyles.caption(
                        context,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            if (_loading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_failure != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 12.h,
                    children: [
                      Text(FailureMessage.message(strings, _failure!)),
                      AppButton(
                        label: strings.retry,
                        width: 150.w,
                        height: 44.h,
                        onPressed: _load,
                      ),
                    ],
                  ),
                ),
              )
            else if (_products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    strings.productsEmptyTitle,
                    style: AppTextStyles.cardDescription(context),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _products.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final p = _products[index];
                    return Container(
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(18.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        spacing: 10.h,
                        children: [
                          Row(
                            spacing: 12.w,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.r),
                                child: SizedBox(
                                  width: 64.r,
                                  height: 76.r,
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
                                      '${strings.priceLabel(p.price)} • Stock: ${p.stock ?? 0}',
                                      style: AppTextStyles.caption(
                                        context,
                                      ).copyWith(color: palette.brand),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Row(
                            spacing: 8.w,
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _generatePost(p),
                                  icon: Icon(
                                    SolarIconsOutline.magicStick_3,
                                    size: 16.r,
                                  ),
                                  label: Text(
                                    strings.generateSocialPost,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: strings.editProduct,
                                onPressed: () => _openCreateOrEdit(p),
                                icon: Icon(
                                  SolarIconsOutline.pen,
                                  color: palette.link,
                                ),
                              ),
                              IconButton(
                                tooltip: strings.deleteProduct,
                                onPressed: () => _delete(p),
                                icon: Icon(
                                  SolarIconsOutline.trashBinTrash,
                                  color: palette.error,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ProductFormSheet extends StatefulWidget {
  final ProductModel? existing;

  const _ProductFormSheet({this.existing});

  static Future<bool?> show(BuildContext context, {ProductModel? existing}) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductFormSheet(existing: existing),
    );
  }

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _titleAr = TextEditingController(
    text: widget.existing?.titleAr ?? '',
  );
  late final _titleEn = TextEditingController(
    text: widget.existing?.titleEn ?? '',
  );
  late final _category = TextEditingController(
    text: widget.existing?.category ?? 'men_tshirts',
  );
  late final _price = TextEditingController(
    text: widget.existing?.price.toString() ?? '',
  );
  late final _stock = TextEditingController(
    text: widget.existing?.stock?.toString() ?? '20',
  );
  late final _image = TextEditingController(
    text:
        widget.existing?.imageUrl ??
        'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600',
  );
  late final _desc = TextEditingController(
    text: widget.existing?.descriptionAr ?? '',
  );
  bool _saving = false;
  bool _checkingDup = false;
  String? _dupMessage;

  @override
  void dispose() {
    _titleAr.dispose();
    _titleEn.dispose();
    _category.dispose();
    _price.dispose();
    _stock.dispose();
    _image.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _checkDuplicate() async {
    if (_titleAr.text.trim().isEmpty || _checkingDup) return;
    setState(() => _checkingDup = true);
    final res = await getIt<AiRepo>().checkDuplicate(
      title: _titleAr.text,
      imageUrl: _image.text,
      category: _category.text,
    );
    if (!mounted) return;
    setState(() => _checkingDup = false);
    final isAr = AppStrings.of(context).isArabic;
    res.fold(
      (_) {},
      (dup) => setState(() {
        _dupMessage = dup.hasPotentialDuplicate
            ? (isAr
                  ? 'تنبيه: يوجد ${dup.matchesCount} منتجات مشابهة في الكتالوج (${dup.inferenceTimeMs}ms)'
                  : 'Warning: ${dup.matchesCount} similar product(s) detected (${dup.inferenceTimeMs}ms)')
            : (isAr
                  ? 'فريد! لا توجد منتجات مكررة (${dup.inferenceTimeMs}ms)'
                  : 'Unique! No duplicates found (${dup.inferenceTimeMs}ms)');
      }),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final repo = getIt<SellerRepo>();
    final price = num.tryParse(_price.text.trim()) ?? 0;
    final stock = int.tryParse(_stock.text.trim()) ?? 0;

    final res = widget.existing == null
        ? await repo.createProduct(
            titleAr: _titleAr.text,
            titleEn: _titleEn.text,
            category: _category.text,
            price: price,
            stock: stock,
            imageUrl: _image.text,
            descriptionAr: _desc.text,
          )
        : await repo.updateProduct(
            widget.existing!.id,
            price: price,
            stock: stock,
            titleAr: _titleAr.text,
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
      (_) => Navigator.of(context).pop(true),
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
            spacing: 12.h,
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
              Text(
                widget.existing == null
                    ? strings.addProduct
                    : strings.editProduct,
                style: AppTextStyles.cardTitle(context),
              ),
              AppTextField(
                controller: _titleAr,
                hint: strings.isArabic
                    ? 'اسم المنتج بالعربية'
                    : 'Title (Arabic)',
                validator: Validators.notEmpty(strings),
              ),
              if (widget.existing == null) ...[
                AppTextField(controller: _titleEn, hint: 'Title (English)'),
                AppTextField(
                  controller: _category,
                  hint: 'Category (e.g. men_tshirts)',
                  validator: Validators.notEmpty(strings),
                ),
              ],
              Row(
                spacing: 10.w,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _price,
                      hint: strings.isArabic ? 'السعر (ج.م)' : 'Price (EGP)',
                      keyboardType: TextInputType.number,
                      validator: Validators.notEmpty(strings),
                    ),
                  ),
                  Expanded(
                    child: AppTextField(
                      controller: _stock,
                      hint: strings.isArabic ? 'المخزون' : 'Stock',
                      keyboardType: TextInputType.number,
                      validator: Validators.notEmpty(strings),
                    ),
                  ),
                ],
              ),
              if (widget.existing == null) ...[
                AppTextField(
                  controller: _image,
                  hint: 'Image URL',
                  keyboardType: TextInputType.url,
                ),
                AppTextField(
                  controller: _desc,
                  hint: strings.productDescription,
                  maxLines: 2,
                ),
                OutlinedButton.icon(
                  onPressed: _checkingDup ? null : _checkDuplicate,
                  icon: const Icon(SolarIconsOutline.shieldCheck, size: 18),
                  label: Text(strings.checkDuplicate),
                ),
                if (_dupMessage != null)
                  Text(
                    _dupMessage!,
                    style: AppTextStyles.caption(
                      context,
                    ).copyWith(color: palette.accent),
                  ),
              ],
              AppButton(
                label: strings.saveChanges,
                isLoading: _saving,
                onPressed: _save,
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

class _SocialScrapeSheet extends StatefulWidget {
  const _SocialScrapeSheet();

  static Future<bool?> show(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _SocialScrapeSheet(),
    );
  }

  @override
  State<_SocialScrapeSheet> createState() => _SocialScrapeSheetState();
}

class _SocialScrapeSheetState extends State<_SocialScrapeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _url = TextEditingController();
  String _platform = 'instagram';
  bool _consent = true;
  bool _loading = false;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || !_consent || _loading) return;
    setState(() => _loading = true);
    final res = await getIt<SellerRepo>().scrapeSocial(
      platform: _platform,
      profileUrl: _url.text,
      consentAgreed: _consent,
    );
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
      (list) {
        AppSnackBar.success(
          context,
          strings.scrapeSocial,
          '${list.length} products imported',
        );
        Navigator.of(context).pop(true);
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
            spacing: 14.h,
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
              Text(
                strings.scrapeSocial,
                style: AppTextStyles.cardTitle(context),
              ),
              ChoiceGroup<String>(
                label: '',
                values: const ['instagram', 'facebook', 'tiktok'],
                selected: _platform,
                labelOf: (v) => v.toUpperCase(),
                onChanged: (v) => setState(() => _platform = v),
              ),
              AppTextField(
                controller: _url,
                hint: 'https://instagram.com/your_brand',
                prefixIcon: SolarIconsOutline.link,
                keyboardType: TextInputType.url,
                validator: Validators.notEmpty(strings),
              ),
              Row(
                spacing: 10.w,
                children: [
                  AppCheckbox(
                    value: _consent,
                    onChanged: (v) => setState(() => _consent = v),
                  ),
                  Expanded(
                    child: Text(
                      strings.isArabic
                          ? 'أوافق على استيراد منتجات صفحتي تلقائياً'
                          : 'I consent to importing products from my social page',
                      style: AppTextStyles.caption(context),
                    ),
                  ),
                ],
              ),
              AppButton(
                label: strings.scrapeSocial,
                isLoading: _loading,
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
