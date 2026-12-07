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

enum _CollectorStageFilter {
  all,
  needsBatch,
  needsDriver,
  readyForDriver,
  inTransit,
}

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
  _CollectorStageFilter _filter = _CollectorStageFilter.all;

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

  bool _needsBatch(OrderModel o) =>
      o.status == 'ready_for_collection' ||
      ((o.packageId ?? '').isEmpty &&
          o.status != 'out_for_delivery' &&
          o.status != 'delivered');

  bool _needsDriver(OrderModel o) =>
      o.status == 'collected_in_hub' && (o.driverName ?? '').trim().isEmpty;

  bool _readyForDriver(OrderModel o) =>
      o.status == 'collected_in_hub' && (o.driverName ?? '').trim().isNotEmpty;

  bool _inTransit(OrderModel o) => o.status == 'out_for_delivery';

  int _countFor(_CollectorStageFilter f) {
    return switch (f) {
      _CollectorStageFilter.all => _orders.length,
      _CollectorStageFilter.needsBatch => _orders.where(_needsBatch).length,
      _CollectorStageFilter.needsDriver => _orders.where(_needsDriver).length,
      _CollectorStageFilter.readyForDriver =>
        _orders.where(_readyForDriver).length,
      _CollectorStageFilter.inTransit => _orders.where(_inTransit).length,
    };
  }

  List<OrderModel> get _filteredOrders {
    return switch (_filter) {
      _CollectorStageFilter.all => _orders,
      _CollectorStageFilter.needsBatch => _orders.where(_needsBatch).toList(),
      _CollectorStageFilter.needsDriver => _orders.where(_needsDriver).toList(),
      _CollectorStageFilter.readyForDriver =>
        _orders.where(_readyForDriver).toList(),
      _CollectorStageFilter.inTransit => _orders.where(_inTransit).toList(),
    };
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
      (msg) async {
        AppSnackBar.success(context, pkgId, msg);
        await _load();
        if (mounted) _assignDriver(pkgId);
      },
    );
  }

  /// Driver names for quick picking. Combines `/admin/users` (when running as
  /// Admin) with distinct driver names already observed on hub orders so real
  /// Collector accounts (which receive 403 on `/admin/users`) still get valid
  /// clickable suggestions alongside manual entry.
  Future<List<String>> _driverNames() async {
    final seen = <String>{};
    final res = await getIt<AdminRepo>().getUsers();
    res.fold((_) {}, (users) {
      for (final u in users) {
        if (u.role == 'driver' && u.name.trim().isNotEmpty) {
          seen.add(u.name.trim());
        }
      }
    });
    for (final o in _orders) {
      final dn = o.driverName?.trim() ?? '';
      if (dn.isNotEmpty) seen.add(dn);
    }
    return seen.toList();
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
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10.h,
            children: [
              AppTextField(controller: pkgCtrl, hint: 'Package ID'),
              if (names.isNotEmpty) ...[
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  children: [
                    for (final n in names)
                      ChoiceChip(
                        label: Text(n),
                        selected: drvCtrl.text.trim() == n,
                        onSelected: (_) => setLocal(() => drvCtrl.text = n),
                      ),
                  ],
                ),
              ],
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

  String _stageHint(OrderModel o, AppStrings strings) {
    if (o.status == 'delivered') return strings.sellerHintDelivered;
    if (o.status == 'out_for_delivery') return strings.inTransit;
    if (_needsDriver(o)) return strings.filterNeedsDriver;
    if (_readyForDriver(o)) {
      return '${strings.filterReadyForDriver} • ${strings.driverLabel(o.driverName!)}';
    }
    if (_needsBatch(o)) return strings.filterNeedsConsolidation;
    return OrderModel.localizedStatus(o.status, strings.isArabic);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final visible = _filteredOrders;

    final filters = [
      (_CollectorStageFilter.all, strings.filterAll),
      (_CollectorStageFilter.needsBatch, strings.filterNeedsConsolidation),
      (_CollectorStageFilter.needsDriver, strings.filterNeedsDriver),
      (_CollectorStageFilter.readyForDriver, strings.filterReadyForDriver),
      (_CollectorStageFilter.inTransit, strings.filterTransit),
    ];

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
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(12.r),
                      decoration: BoxDecoration(
                        color: palette.accent.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: palette.accent.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 8.w,
                        children: [
                          Icon(
                            SolarIconsBold.infoCircle,
                            size: 18.r,
                            color: palette.accent,
                          ),
                          Expanded(
                            child: Text(
                              strings.collectorGuide,
                              style: AppTextStyles.caption(
                                context,
                              ).copyWith(color: palette.text, height: 1.45),
                            ),
                          ),
                        ],
                      ),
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
                            onPressed: () {
                              final target =
                                  _orders.where(_needsDriver).firstOrNull ??
                                  _orders.firstOrNull;
                              _assignDriver(target?.packageId ?? 'PKG-OCT-9001');
                            },
                            height: 46.h,
                            radius: 14.r,
                            textStyle: AppTextStyles.caption(
                              context,
                            ).copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 36.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: filters.length,
                        separatorBuilder: (_, _) => SizedBox(width: 8.w),
                        itemBuilder: (context, i) {
                          final (f, label) = filters[i];
                          final active = _filter == f;
                          final count = _countFor(f);
                          return GestureDetector(
                            onTap: () => setState(() => _filter = f),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: active
                                    ? palette.brand
                                    : palette.fieldFill,
                                borderRadius: BorderRadius.circular(18.r),
                                border: Border.all(
                                  color: active
                                      ? palette.brand
                                      : palette.border,
                                ),
                              ),
                              child: Text(
                                '$label ($count)',
                                style: AppTextStyles.caption(context).copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? palette.onBrand
                                      : palette.text,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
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
            else if (visible.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    strings.noOrdersYet,
                    style: AppTextStyles.cardDescription(context),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: visible.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final o = visible[index];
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
                                  Text(
                                    _stageHint(o, strings),
                                    style: AppTextStyles.caption(context)
                                        .copyWith(
                                          color: _needsDriver(o)
                                              ? palette.brand
                                              : palette.textSecondary,
                                          fontWeight: _needsDriver(o)
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: strings.assignDriver,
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
