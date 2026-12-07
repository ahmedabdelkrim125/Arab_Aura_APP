import 'dart:math';
import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_checkbox.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../../admin/data/repo/admin_repo.dart';
import '../data/repo/collector_repo.dart';

class CollectorOrdersPage extends StatefulWidget {
  const CollectorOrdersPage({super.key});

  @override
  State<CollectorOrdersPage> createState() => _CollectorOrdersPageState();
}

class _CollectorOrdersPageState extends State<CollectorOrdersPage> {
  bool _loading = true;
  bool _submitting = false;
  Failure? _failure;
  List<OrderModel> _orders = const [];
  final Set<String> _selectedIds = {};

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
    final res = await getIt<CollectorRepo>().getCollectorOrders();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (list) => setState(() {
        _loading = false;
        _orders = list;
        _selectedIds.clear();
      }),
    );
  }

  Future<void> _consolidate() async {
    if (_selectedIds.isEmpty || _submitting) return;
    final pkgId = 'PKG-OCT-${1000 + Random().nextInt(8999)}';
    setState(() => _submitting = true);
    final res = await getIt<CollectorRepo>().consolidate(
      packageId: pkgId,
      orderIds: _selectedIds.toList(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) {
        AppSnackBar.success(context, pkgId, msg);
        _load();
      },
    );
  }

  /// Driver names for the picker. The backend matches a driver to deliveries
  /// by exact name, so picking from the real list avoids typos. Falls back to
  /// an empty list (free-text field) if this account can't list users.
  Future<List<String>> _driverNames() async {
    final res = await getIt<AdminRepo>().getUsers();
    return res.fold(
      (_) => const <String>[],
      (users) => users
          .where((u) => u.role == 'driver' && u.name.trim().isNotEmpty)
          .map((u) => u.name.trim())
          .toSet()
          .toList(),
    );
  }

  Future<void> _assignDriver(String initialPkg) async {
    final pkgCtrl = TextEditingController(text: initialPkg);
    final names = await _driverNames();
    if (!mounted) return;
    final drvCtrl = TextEditingController(
      text: names.isNotEmpty ? names.first : '',
    );
    final strings = AppStrings.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(strings.assignDriver),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 10.h,
            children: [
              AppTextField(controller: pkgCtrl, hint: 'Package ID'),
              if (names.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: drvCtrl.text,
                  isExpanded: true,
                  items: [
                    for (final n in names)
                      DropdownMenuItem(value: n, child: Text(n)),
                  ],
                  onChanged: (v) => setLocal(() => drvCtrl.text = v ?? ''),
                )
              else
                AppTextField(
                  controller: drvCtrl,
                  hint: strings.isArabic
                      ? 'اسم السائق (مطابق لاسمه في حسابه)'
                      : "Driver's name (exactly as in their account)",
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(strings.assignDriver),
            ),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final res = await getIt<CollectorRepo>().assignDriver(
      packageId: pkgCtrl.text,
      driverName: drvCtrl.text,
    );
    if (!mounted) return;
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (msg) {
        AppSnackBar.success(context, strings.assignDriver, msg);
        _load();
      },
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
                    Text(
                      strings.navConsolidate,
                      style: AppTextStyles.authTitle(
                        context,
                      ).copyWith(fontSize: 26.sp),
                    ),
                    Row(
                      spacing: 10.w,
                      children: [
                        Expanded(
                          child: AppButton(
                            label:
                                '${strings.consolidateBatch} (${_selectedIds.length})',
                            isLoading: _submitting,
                            onPressed: _selectedIds.isEmpty
                                ? null
                                : _consolidate,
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
                            label: strings.assignDriver,
                            variant: AppButtonVariant.outlined,
                            onPressed: () => _assignDriver(
                              _orders.isNotEmpty
                                  ? (_orders.first.packageId ?? 'PKG-OCT-9001')
                                  : 'PKG-OCT-9001',
                            ),
                            height: 46.h,
                            radius: 14.r,
                            textStyle: AppTextStyles.caption(
                              context,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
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
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _orders.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final o = _orders[index];
                    final selected = _selectedIds.contains(o.lookupId);
                    return InkWell(
                      borderRadius: BorderRadius.circular(16.r),
                      onTap: () => setState(() {
                        if (selected) {
                          _selectedIds.remove(o.lookupId);
                        } else {
                          _selectedIds.add(o.lookupId);
                        }
                      }),
                      child: Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: selected ? palette.brand : palette.border,
                          ),
                        ),
                        child: Row(
                          spacing: 12.w,
                          children: [
                            AppCheckbox(
                              value: selected,
                              onChanged: (v) => setState(() {
                                if (v) {
                                  _selectedIds.add(o.lookupId);
                                } else {
                                  _selectedIds.remove(o.lookupId);
                                }
                              }),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4.h,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        o.orderNumber,
                                        style: AppTextStyles.fieldLabel(
                                          context,
                                        ),
                                      ),
                                      Text(
                                        o.packageId ?? '-',
                                        style: AppTextStyles.caption(
                                          context,
                                        ).copyWith(color: palette.accent),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${o.city}, ${o.governorate} • ${OrderModel.localizedStatus(o.status, strings.isArabic)}',
                                    style: AppTextStyles.cardDescription(
                                      context,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _assignDriver(o.packageId ?? 'PKG-OCT-9001'),
                              icon: Icon(
                                SolarIconsOutline.delivery,
                                color: palette.brand,
                              ),
                            ),
                          ],
                        ),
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
