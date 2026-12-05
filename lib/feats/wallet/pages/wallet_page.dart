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
import 'package:arab_ora_app/core/widgets/app_snackbar.dart';
import 'package:arab_ora_app/core/widgets/app_text_field.dart';
import '../../auth/widgets/choice_group.dart';
import '../../home/shell/home_colors.dart';
import '../../products/widgets/circle_icon_button.dart';
import '../data/models/wallet_models.dart';
import '../data/repo/wallet_repo.dart';

class WalletPage extends StatefulWidget {
  final bool showBack;

  const WalletPage({super.key, this.showBack = true});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  bool _loading = true;
  Failure? _failure;
  WalletSummary _wallet = const WalletSummary(balance: 0, transactions: []);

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
    final res = await getIt<WalletRepo>().getMyWallet();
    if (!mounted) return;
    res.fold(
      (f) => setState(() {
        _loading = false;
        _failure = f;
      }),
      (data) => setState(() {
        _loading = false;
        _wallet = data;
      }),
    );
  }

  Future<void> _openAction({required bool isDeposit}) async {
    final updated = await _WalletActionSheet.show(
      context,
      isDeposit: isDeposit,
    );
    if (updated != null && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    final body = SafeArea(
      bottom: !widget.showBack ? false : true,
      child: RefreshIndicator(
        color: palette.brand,
        backgroundColor: palette.card,
        onRefresh: _load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 18.h,
                  children: [
                    Row(
                      spacing: 12.w,
                      children: [
                        if (widget.showBack)
                          CircleIconButton(
                            icon: isRtl
                                ? SolarIconsOutline.arrowRight
                                : SolarIconsOutline.arrowLeft,
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                        Expanded(
                          child: Text(
                            strings.myWallet,
                            style: AppTextStyles.authTitle(
                              context,
                            ).copyWith(fontSize: 24.sp),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20.r),
                      decoration: BoxDecoration(
                        gradient: palette.primaryGradient,
                        borderRadius: BorderRadius.circular(24.r),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12.h,
                        children: [
                          Text(
                            strings.currentBalance,
                            style: AppTextStyles.caption(context).copyWith(
                              color: palette.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                          Text(
                            strings.priceLabel(_wallet.balance),
                            style: AppTextStyles.authTitle(context).copyWith(
                              color: palette.onPrimary,
                              fontSize: 32.sp,
                            ),
                          ),
                          Row(
                            spacing: 12.w,
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: strings.deposit,
                                  leading: Icon(
                                    SolarIconsOutline.addCircle,
                                    color: palette.primary,
                                    size: 18.r,
                                  ),
                                  backgroundColor: palette.onPrimary,
                                  foregroundColor: palette.primary,
                                  height: 44.h,
                                  radius: 14.r,
                                  showShadow: false,
                                  onPressed: () => _openAction(isDeposit: true),
                                ),
                              ),
                              Expanded(
                                child: AppButton(
                                  label: strings.withdraw,
                                  leading: Icon(
                                    SolarIconsOutline.cashOut,
                                    color: palette.onPrimary,
                                    size: 18.r,
                                  ),
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.16,
                                  ),
                                  foregroundColor: palette.onPrimary,
                                  height: 44.h,
                                  radius: 14.r,
                                  showShadow: false,
                                  onPressed: () =>
                                      _openAction(isDeposit: false),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Text(
                      strings.transactionsHistory,
                      style: AppTextStyles.cardTitle(
                        context,
                      ).copyWith(fontSize: 17.sp),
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
                      Text(
                        FailureMessage.message(strings, _failure!),
                        style: AppTextStyles.cardDescription(context),
                      ),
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
            else if (_wallet.transactions.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8.h,
                    children: [
                      Icon(
                        SolarIconsOutline.wallet,
                        size: 48.r,
                        color: palette.textSecondary,
                      ),
                      Text(
                        strings.noTransactions,
                        style: AppTextStyles.cardDescription(context),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                sliver: SliverList.separated(
                  itemCount: _wallet.transactions.length,
                  separatorBuilder: (_, _) => SizedBox(height: 10.h),
                  itemBuilder: (context, index) {
                    final tx = _wallet.transactions[index];
                    final isCredit =
                        tx.type.contains('deposit') ||
                        tx.type.contains('payout') ||
                        tx.type.contains('credit');
                    return Container(
                      padding: EdgeInsets.all(14.r),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: palette.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40.r,
                            height: 40.r,
                            decoration: BoxDecoration(
                              color: (isCredit ? palette.accent : palette.error)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Icon(
                              isCredit
                                  ? SolarIconsOutline.arrowDown
                                  : SolarIconsOutline.arrowUp,
                              color: isCredit ? palette.accent : palette.error,
                              size: 20.r,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 2.h,
                              children: [
                                Text(
                                  tx.description.isNotEmpty
                                      ? tx.description
                                      : tx.type,
                                  style: AppTextStyles.fieldLabel(context),
                                ),
                                Text(
                                  tx.paymentMethod,
                                  style: AppTextStyles.caption(
                                    context,
                                  ).copyWith(fontSize: 12.sp),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${isCredit ? '+' : '-'}${strings.priceLabel(tx.amount)}',
                            style: AppTextStyles.fieldLabel(context).copyWith(
                              color: isCredit ? palette.accent : palette.error,
                            ),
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

    if (!widget.showBack) return body;
    return Scaffold(backgroundColor: palette.background, body: body);
  }
}

class _WalletActionSheet extends StatefulWidget {
  final bool isDeposit;

  const _WalletActionSheet({required this.isDeposit});

  static Future<WalletSummary?> show(
    BuildContext context, {
    required bool isDeposit,
  }) {
    return showModalBottomSheet<WalletSummary>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _WalletActionSheet(isDeposit: isDeposit),
    );
  }

  @override
  State<_WalletActionSheet> createState() => _WalletActionSheetState();
}

class _WalletActionSheetState extends State<_WalletActionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _detail = TextEditingController();
  String _method = 'vodafone_cash';
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    final amount = num.tryParse(_amount.text.trim()) ?? 0;
    if (amount <= 0) return;

    setState(() => _saving = true);
    final repo = getIt<WalletRepo>();
    final res = widget.isDeposit
        ? await repo.deposit(
            amount: amount,
            paymentMethod: _method,
            reference: _detail.text,
          )
        : await repo.withdraw(
            amount: amount,
            paymentMethod: _method,
            accountDetail: _detail.text,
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
      (summary) {
        AppSnackBar.success(
          context,
          widget.isDeposit ? strings.depositSuccess : strings.withdrawSuccess,
          strings.priceLabel(summary.balance),
        );
        Navigator.of(context).pop(summary);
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
                widget.isDeposit ? strings.deposit : strings.withdraw,
                style: AppTextStyles.cardTitle(context),
              ),
              ChoiceGroup<String>(
                label: strings.paymentMethodLabel,
                values: const ['vodafone_cash', 'instapay'],
                selected: _method,
                labelOf: (v) => v == 'vodafone_cash'
                    ? strings.vodafoneCash
                    : strings.instapay,
                onChanged: (v) => setState(() => _method = v),
              ),
              AppTextField(
                controller: _amount,
                hint: strings.amount,
                prefixIcon: SolarIconsOutline.banknote,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: Validators.notEmpty(strings),
              ),
              AppTextField(
                controller: _detail,
                hint: widget.isDeposit
                    ? strings.referenceNumber
                    : strings.accountDetailsLabel,
                prefixIcon: SolarIconsOutline.document,
                textInputAction: TextInputAction.done,
                validator: Validators.notEmpty(strings),
              ),
              AppButton(
                label: widget.isDeposit ? strings.deposit : strings.withdraw,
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
