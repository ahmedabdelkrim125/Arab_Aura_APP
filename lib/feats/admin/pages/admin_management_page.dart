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
import '../../auth/widgets/choice_group.dart';
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../data/models/admin_models.dart';
import '../data/repo/admin_repo.dart';

class AdminManagementPage extends StatefulWidget {
  const AdminManagementPage({super.key});

  @override
  State<AdminManagementPage> createState() => _AdminManagementPageState();
}

class _AdminManagementPageState extends State<AdminManagementPage> {
  bool _showBrands = false;
  bool _loading = true;
  List<OrderModel> _orders = const [];
  List<AdminBrand> _brands = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final repo = getIt<AdminRepo>();
    final ordersRes = await repo.getOrders();
    final brandsRes = await repo.getBrands();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _orders = ordersRes.fold((_) => const [], (l) => l);
      _brands = brandsRes.fold((_) => const [], (l) => l);
    });
  }

  Future<void> _addBrand() async {
    final nameCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: 'شراكة براندات محلية');
    final rateCtrl = TextEditingController(text: '10%');
    final strings = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(strings.addBrand),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10.h,
          children: [
            AppTextField(controller: nameCtrl, hint: strings.storeName),
            AppTextField(controller: typeCtrl, hint: 'Contract Type'),
            AppTextField(controller: rateCtrl, hint: 'Commission Rate'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(strings.isArabic ? 'إلغاء' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(strings.addBrand),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await getIt<AdminRepo>().createBrand(
      storeName: nameCtrl.text,
      contractType: typeCtrl.text,
      commissionRate: rateCtrl.text,
    );
    if (!mounted) return;
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
  }

  Future<void> _approveBrand(AdminBrand b) async {
    final res = await getIt<AdminRepo>().updateBrandStatus(b.id, 'approved');
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
  }

  Future<void> _deleteOrder(OrderModel o) async {
    final res = await getIt<AdminRepo>().deleteOrder(o.lookupId);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (_) => _load(),
    );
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          strings.navManagement,
                          style: AppTextStyles.authTitle(
                            context,
                          ).copyWith(fontSize: 26.sp),
                        ),
                        if (_showBrands)
                          SizedBox(
                            width: 140.w,
                            child: AppButton(
                              label: strings.addBrand,
                              onPressed: _addBrand,
                              height: 42.h,
                              radius: 12.r,
                              backgroundColor: palette.brand,
                              foregroundColor: palette.onBrand,
                              textStyle: AppTextStyles.caption(
                                context,
                              ).copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                      ],
                    ),
                    ChoiceGroup<bool>(
                      label: '',
                      values: const [false, true],
                      selected: _showBrands,
                      labelOf: (v) =>
                          v ? strings.brandsAndContracts : strings.navOrders,
                      onChanged: (v) => setState(() => _showBrands = v),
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
            else if (!_showBrands)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final o = _orders[index];
                    return Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4.h,
                              children: [
                                Text(
                                  '${o.orderNumber} • ${strings.priceLabel(o.totalAmount)}',
                                  style: AppTextStyles.fieldLabel(context),
                                ),
                                Text(
                                  '${o.customerName} • ${OrderModel.localizedStatus(o.status, strings.isArabic)}',
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _deleteOrder(o),
                            icon: Icon(
                              SolarIconsOutline.trashBinTrash,
                              color: palette.error,
                              size: 20.r,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _brands.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final b = _brands[index];
                    return Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4.h,
                              children: [
                                Text(
                                  b.label(strings.isArabic),
                                  style: AppTextStyles.fieldLabel(context),
                                ),
                                Text(
                                  '${b.status} • ${b.sellerName}',
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                          if (b.status != 'approved' && b.status != 'active')
                            TextButton(
                              onPressed: () => _approveBrand(b),
                              child: Text(strings.approve),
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
