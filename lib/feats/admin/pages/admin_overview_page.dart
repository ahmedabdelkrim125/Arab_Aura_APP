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
import '../../ai/data/models/ai_models.dart';
import '../../ai/data/repo/ai_repo.dart';
import '../../home/shell/home_colors.dart';
import '../../orders/data/models/order_model.dart';
import '../data/models/admin_models.dart';
import '../data/repo/admin_repo.dart';

class AdminOverviewPage extends StatefulWidget {
  const AdminOverviewPage({super.key});

  @override
  State<AdminOverviewPage> createState() => _AdminOverviewPageState();
}

class _AdminOverviewPageState extends State<AdminOverviewPage> {
  bool _loading = true;
  Failure? _failure;
  AdminStats? _stats;
  AdminAnalytics? _analytics;
  AiModelMetrics? _aiMetrics;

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
    final repo = getIt<AdminRepo>();
    final statsRes = await repo.getStats();
    final analyticsRes = await repo.getAnalytics();
    final aiRes = await getIt<AiRepo>().getModelMetrics();
    if (!mounted) return;
    statsRes.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (stats) => setState(() {
        _loading = false;
        _stats = stats;
        _analytics = analyticsRes.fold((_) => null, (a) => a);
        _aiMetrics = aiRes.fold((_) => null, (m) => m);
      }),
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
                    strings.roleAdminTitle,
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
                  else if (_stats != null) ...[
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12.h,
                      crossAxisSpacing: 12.w,
                      childAspectRatio: 1.55,
                      children: [
                        _KpiCard(
                          label: strings.isArabic
                              ? 'إجمالي الإيرادات'
                              : 'Total Revenue',
                          value: strings.priceLabel(_stats!.totalRevenue),
                          icon: SolarIconsBold.graphUp,
                        ),
                        _KpiCard(
                          label: strings.isArabic
                              ? 'عمولة المنصة'
                              : 'Commission',
                          value: strings.priceLabel(_stats!.platformCommission),
                          icon: SolarIconsBold.walletMoney,
                        ),
                        _KpiCard(
                          label: strings.navUsers,
                          value: '${_stats!.totalUsers}',
                          icon: SolarIconsBold.usersGroupRounded,
                        ),
                        _KpiCard(
                          label: strings.navOrders,
                          value:
                              '${_stats!.totalOrders} (${_stats!.activeOrders} active)',
                          icon: SolarIconsBold.billList,
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    if (_analytics != null) ...[
                      _SectionCard(
                        title: strings.isArabic
                            ? 'الطلبات حسب الحالة'
                            : 'Orders by Status',
                        children: [
                          for (final b in _analytics!.ordersByStatus)
                            _RowLine(
                              label: OrderModel.localizedStatus(
                                b.label,
                                strings.isArabic,
                              ),
                              trailing:
                                  '${b.count} • ${strings.priceLabel(b.revenue)}',
                            ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionCard(
                        title: strings.isArabic
                            ? 'توزيع المحافظات'
                            : 'Top Governorates',
                        children: [
                          for (final b in _analytics!.ordersByGovernorate)
                            _RowLine(
                              label: b.label,
                              trailing:
                                  '${b.count} • ${strings.priceLabel(b.revenue)}',
                            ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      _SectionCard(
                        title: strings.isArabic
                            ? 'أفضل البراندات'
                            : 'Top Brands',
                        children: [
                          for (final b in _analytics!.topBrands)
                            _RowLine(
                              label: b.label,
                              trailing:
                                  '${b.count} pcs • ${strings.priceLabel(b.revenue)}',
                            ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                    ],
                    if (_aiMetrics != null)
                      _SectionCard(
                        title: strings.aiModelMetrics,
                        children: [
                          _RowLine(
                            label: 'Accuracy',
                            trailing: '${_aiMetrics!.accuracyPercent}%',
                          ),
                          _RowLine(
                            label: 'Top-3 Accuracy',
                            trailing: '${_aiMetrics!.top3Percent}%',
                          ),
                          _RowLine(
                            label: 'Macro F1',
                            trailing: '${_aiMetrics!.macroF1Percent}%',
                          ),
                          _RowLine(
                            label: 'Top-5 Visual Recall',
                            trailing:
                                '${_aiMetrics!.recall5Percent.toStringAsFixed(1)}%',
                          ),
                          _RowLine(
                            label: 'Mean CPU Latency',
                            trailing: '${_aiMetrics!.meanLatencyMs} ms',
                          ),
                        ],
                      ),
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

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(
                    context,
                  ).copyWith(fontSize: 12.sp),
                ),
              ),
              Icon(icon, color: palette.brand, size: 20.r),
            ],
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle(
              context,
            ).copyWith(fontSize: 17.sp, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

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
          Text(title, style: AppTextStyles.fieldLabel(context)),
          ...children,
        ],
      ),
    );
  }
}

class _RowLine extends StatelessWidget {
  final String label;
  final String trailing;

  const _RowLine({required this.label, required this.trailing});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.caption(context)),
        Text(
          trailing,
          style: AppTextStyles.fieldLabel(
            context,
          ).copyWith(color: palette.brand, fontSize: 13.sp),
        ),
      ],
    );
  }
}
