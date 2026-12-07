import 'package:flutter/material.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/di/injection.dart';
import 'package:arab_ora_app/core/errors/failure.dart';
import 'package:arab_ora_app/core/errors/failure_message.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';
import 'package:arab_ora_app/core/widgets/app_button.dart';
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../../core/const/app_colors.dart';
import '../../ai/data/repo/ai_repo.dart';
import '../../home/shell/home_colors.dart';
import '../data/models/seller_models.dart';
import '../data/repo/seller_repo.dart';

class SellerDashboardPage extends StatefulWidget {
  const SellerDashboardPage({super.key});

  @override
  State<SellerDashboardPage> createState() => _SellerDashboardPageState();
}

class _SellerDashboardPageState extends State<SellerDashboardPage> {
  final _aiQuery = TextEditingController();
  bool _loading = true;
  bool _askingAi = false;
  Failure? _failure;
  SellerMetrics? _metrics;
  String? _aiReply;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _aiQuery.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failure = null;
    });
    final res = await getIt<SellerRepo>().getMetrics();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (data) => setState(() {
        _loading = false;
        _metrics = data;
      }),
    );
  }

  Future<void> _askAi() async {
    final q = _aiQuery.text.trim();
    if (q.isEmpty || _askingAi) return;
    FocusScope.of(context).unfocus();
    setState(() => _askingAi = true);
    final res = await getIt<AiRepo>().marketAssistant(
      query: q,
      storeName: _metrics?.brandName,
    );
    if (!mounted) return;
    setState(() => _askingAi = false);
    final strings = AppStrings.of(context);
    res.fold(
      (f) => AppSnackBar.show(
        context,
        type: FailureMessage.snackType(f),
        title: FailureMessage.title(strings, f),
        message: FailureMessage.message(strings, f),
      ),
      (reply) => setState(() => _aiReply = reply),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4.h,
                        children: [
                          Text(
                            _metrics?.brandName.isNotEmpty == true
                                ? _metrics!.brandName
                                : strings.sellerDashboard,
                            style: AppTextStyles.authTitle(
                              context,
                            ).copyWith(fontSize: 26.sp),
                          ),
                          Text(
                            strings.sellerDashboard,
                            style: AppTextStyles.cardDescription(context),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.wallet),
                        icon: Icon(
                          SolarIconsBold.wallet,
                          color: palette.brand,
                          size: 28.r,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 18.h),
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
                  else if (_metrics != null) ...[
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12.h,
                      crossAxisSpacing: 12.w,
                      childAspectRatio: 1.5,
                      children: [
                        _KpiTile(
                          label: strings.grossSales,
                          value: strings.priceLabel(_metrics!.grossSales),
                          icon: SolarIconsBold.graphUp,
                          color: palette.brand,
                        ),
                        _KpiTile(
                          label: strings.netSales,
                          value: strings.priceLabel(_metrics!.netSales),
                          icon: SolarIconsBold.walletMoney,
                          color: palette.accent,
                        ),
                        _KpiTile(
                          label: strings.unitsSold,
                          value: '${_metrics!.unitsSold}',
                          icon: SolarIconsBold.bagCheck,
                          color: palette.link,
                        ),
                        _KpiTile(
                          label: strings.conversionRate,
                          value: _metrics!.conversionRate,
                          icon: SolarIconsBold.chartSquare,
                          color: AppColors.navyLight,
                        ),
                      ],
                    ),
                    SizedBox(height: 18.h),
                    if (_metrics!.dailyAnalytics.isNotEmpty) ...[
                      Container(
                        padding: EdgeInsets.all(16.r),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: BorderRadius.circular(18.r),
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 14.h,
                          children: [
                            Text(
                              strings.isArabic
                                  ? 'مبيعات آخر 7 أيام'
                                  : 'Last 7 days sales',
                              style: AppTextStyles.fieldLabel(context),
                            ),
                            SizedBox(
                              height: 110.h,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (final d in _metrics!.dailyAnalytics)
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        spacing: 6.h,
                                        children: [
                                          Container(
                                            width: 18.w,
                                            height:
                                                (d.heightPercent.clamp(
                                                      12,
                                                      100,
                                                    ) /
                                                    100) *
                                                72.h,
                                            decoration: BoxDecoration(
                                              gradient: palette.primaryGradient,
                                              borderRadius:
                                                  BorderRadius.circular(6.r),
                                            ),
                                          ),
                                          Text(
                                            d.day,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles.caption(
                                              context,
                                            ).copyWith(fontSize: 10.sp),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 18.h),
                    ],
                  ],
                  Container(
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
                          spacing: 8.w,
                          children: [
                            Icon(
                              SolarIconsBold.magicStick_3,
                              color: palette.accent,
                            ),
                            Text(
                              strings.aiMarketAssistant,
                              style: AppTextStyles.cardTitle(
                                context,
                              ).copyWith(fontSize: 16.sp),
                            ),
                          ],
                        ),
                        AppTextField(
                          controller: _aiQuery,
                          hint: strings.askMarketPlaceholder,
                          maxLines: 2,
                        ),
                        AppButton(
                          label: strings.analyzeNow,
                          isLoading: _askingAi,
                          onPressed: _askAi,
                          height: 46.h,
                          radius: 14.r,
                          backgroundColor: palette.brand,
                          foregroundColor: palette.onBrand,
                        ),
                        if (_aiReply != null && _aiReply!.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.r),
                            decoration: BoxDecoration(
                              color: palette.fieldFill,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              _aiReply!,
                              style: AppTextStyles.cardDescription(
                                context,
                              ).copyWith(color: palette.text),
                            ),
                          ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Icon(icon, color: color, size: 20.r),
            ],
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.cardTitle(
              context,
            ).copyWith(fontSize: 18.sp, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
