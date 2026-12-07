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
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../data/models/hub_models.dart';
import '../data/repo/collector_repo.dart';

class CollectorHubsPage extends StatefulWidget {
  const CollectorHubsPage({super.key});

  @override
  State<CollectorHubsPage> createState() => _CollectorHubsPageState();
}

class _CollectorHubsPageState extends State<CollectorHubsPage> {
  bool _loading = true;
  Failure? _failure;
  HubMetrics? _metrics;
  List<MicroHub> _hubs = const [];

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
    final repo = getIt<CollectorRepo>();
    final hubsRes = await repo.getHubs();
    final metricsRes = await repo.getMetrics();
    if (!mounted) return;
    hubsRes.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (hubs) {
        setState(() {
          _loading = false;
          _hubs = hubs;
          _metrics = metricsRes.fold((_) => null, (m) => m);
        });
      },
    );
  }

  Future<void> _showPackages(MicroHub hub) async {
    final res = await getIt<CollectorRepo>().getHubPackages(hub.code);
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final packages = res.fold((_) => const <HubPackage>[], (list) => list);
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      backgroundColor: context.colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.all(20.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12.h,
          children: [
            Text(
              '${strings.hubPackages} • ${hub.code}',
              style: AppTextStyles.cardTitle(context),
            ),
            if (packages.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Text(
                  strings.noOrdersYet,
                  style: AppTextStyles.cardDescription(context),
                ),
              )
            else
              for (final pkg in packages)
                ListTile(
                  leading: const Icon(SolarIconsOutline.box),
                  title: Text(pkg.packageId),
                  subtitle: Text(
                    '${OrderModel.localizedStatus(pkg.status, strings.isArabic)}'
                    '${pkg.driverName.isEmpty ? '' : ' • ${strings.driverLabel(pkg.driverName)}'}',
                  ),
                  trailing: Text('${pkg.ordersCount}'),
                ),
          ],
        ),
      ),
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
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Text(
                    strings.activeHubs,
                    style: AppTextStyles.authTitle(
                      context,
                    ).copyWith(fontSize: 26.sp),
                  ),
                  SizedBox(height: 16.h),
                  if (_loading)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 48.h),
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  else if (_failure != null)
                    Column(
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
                    )
                  else ...[
                    if (_metrics != null) ...[
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          gradient: palette.primaryGradient,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 10.h,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${strings.handledLabel}: ${_metrics!.totalHandled}',
                                  style: AppTextStyles.cardTitle(
                                    context,
                                  ).copyWith(color: palette.onPrimary),
                                ),
                                Text(
                                  _metrics!.hubCapacityUsed,
                                  style: AppTextStyles.cardTitle(
                                    context,
                                  ).copyWith(color: palette.onPrimary),
                                ),
                              ],
                            ),
                            Text(
                              '${strings.pendingLabel}: ${_metrics!.pendingCollection} • '
                              '${strings.inHubLabel}: ${_metrics!.receivedInHub} • '
                              '${strings.dispatchedLabel}: ${_metrics!.dispatchedToDrivers}',
                              style: AppTextStyles.caption(context).copyWith(
                                color: palette.onPrimary.withValues(
                                  alpha: 0.85,
                                ),
                              ),
                            ),
                            if (_metrics!.consolidationSavings.isNotEmpty)
                              Text(
                                _metrics!.consolidationSavings,
                                style: AppTextStyles.caption(context).copyWith(
                                  color: palette.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16.h),
                    ],
                    for (final hub in _hubs) ...[
                      InkWell(
                        borderRadius: BorderRadius.circular(18.r),
                        onTap: () => _showPackages(hub),
                        child: Container(
                          padding: EdgeInsets.all(16.r),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: palette.border),
                          ),
                          child: Row(
                            spacing: 12.w,
                            children: [
                              Container(
                                width: 44.r,
                                height: 44.r,
                                decoration: BoxDecoration(
                                  color: palette.brand.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Icon(
                                  SolarIconsBold.buildings,
                                  color: palette.brand,
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  spacing: 4.h,
                                  children: [
                                    Text(
                                      hub.label(strings.isArabic),
                                      style: AppTextStyles.fieldLabel(context),
                                    ),
                                    Text(
                                      '${hub.code} • ${hub.city}, ${hub.governorate}',
                                      style: AppTextStyles.caption(context),
                                    ),
                                    Text(
                                      hub.address,
                                      style: AppTextStyles.cardDescription(
                                        context,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                    ],
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
