import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:arab_ora_app/core/widgets/fade_slide_in.dart';

import '../../auth/data/repo/auth_repo.dart';
import '../../home/shell/home_colors.dart';
import '../../products/widgets/circle_icon_button.dart';
import '../data/logic/checkout_cubit.dart';
import '../data/logic/checkout_state.dart';
import '../data/models/checkout_args.dart';
import '../data/repo/orders_repo.dart';
import '../data/storage/saved_address_store.dart';
import 'address_form_controller.dart';
import 'widgets/address_step.dart';
import 'widgets/checkout_stepper.dart';
import 'widgets/confirm_step.dart';
import 'widgets/delivery_step.dart';
import 'widgets/order_success_view.dart';
import 'widgets/review_step.dart';

class CheckoutPage extends StatelessWidget {
  final CheckoutArgs args;

  const CheckoutPage({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CheckoutCubit>(
      create: (_) => CheckoutCubit(getIt<OrdersRepo>(), args),
      child: const _CheckoutView(),
    );
  }
}

class _CheckoutView extends StatefulWidget {
  const _CheckoutView();

  @override
  State<_CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<_CheckoutView> {
  final AddressFormController _form = AddressFormController();

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  Future<void> _prefill() async {
    final auth = getIt<AuthRepo>();

    // 1) Account data we already have on the device.
    final saved = await auth.getSavedUser();
    if (!mounted) return;
    if (saved != null) _form.prefillFrom(saved);

    // 2) Last used address (governorate / city / street).
    final lastAddress = await SavedAddressStore.read();
    if (!mounted) return;
    if (lastAddress != null) _form.prefillFromAddress(lastAddress);

    // 3) The login response may not include the phone: ask /auth/me once.
    if (!_form.hasPhone) {
      final fresh = await auth.refreshSavedUser();
      if (!mounted || fresh == null) return;
      _form.prefillFrom(fresh);
    }
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _goHome() {
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(AppRoutes.customerHome, (route) => false);
  }

  void _onBack() {
    final cubit = context.read<CheckoutCubit>();
    if (cubit.state.isSuccess) {
      _goHome();
      return;
    }
    if (!cubit.back()) Navigator.of(context).maybePop();
  }

  void _onPrimary(CheckoutState state) {
    final cubit = context.read<CheckoutCubit>();
    switch (state.step) {
      case CheckoutStep.review:
      case CheckoutStep.delivery:
        cubit.next();
      case CheckoutStep.address:
        FocusScope.of(context).unfocus();
        final address = _form.validated();
        if (address != null) cubit.saveAddress(address);
      case CheckoutStep.confirm:
        cubit.submit();
    }
  }

  void _onStateChanged(BuildContext context, CheckoutState state) {
    final strings = AppStrings.of(context);
    if (state.submitStatus == CheckoutSubmitStatus.failure &&
        state.failure != null) {
      AppSnackBar.show(
        context,
        type: FailureMessage.snackType(state.failure!),
        title: FailureMessage.title(strings, state.failure!),
        message: FailureMessage.message(strings, state.failure!),
      );
    }
  }

  Widget _stepBody(CheckoutState state) {
    return switch (state.step) {
      CheckoutStep.review => ReviewStep(state: state),
      CheckoutStep.address => AddressStep(form: _form),
      CheckoutStep.delivery => DeliveryStep(state: state),
      CheckoutStep.confirm => ConfirmStep(state: state),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;

    return BlocConsumer<CheckoutCubit, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: _onStateChanged,
      builder: (context, state) {
        final canPop =
            !state.isSubmitting &&
            !state.isSuccess &&
            state.step == CheckoutStep.review;

        return PopScope(
          canPop: canPop,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBack();
          },
          child: Scaffold(
            backgroundColor: palette.background,
            body: SafeArea(
              child: state.isSuccess
                  ? OrderSuccessView(
                      orderNumber: state.result?.orderNumber,
                      onContinue: _goHome,
                    )
                  : Column(
                      children: [
                        _Header(onBack: _onBack, enabled: !state.isSubmitting),
                        Padding(
                          padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 16.h),
                          child: CheckoutStepper(current: state.step),
                        ),
                        Expanded(
                          child: FadeSlideIn(
                            key: ValueKey(state.step),
                            child: SingleChildScrollView(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: EdgeInsets.fromLTRB(
                                24.w,
                                4.h,
                                24.w,
                                24.h,
                              ),
                              child: _stepBody(state),
                            ),
                          ),
                        ),
                        _BottomBar(
                          state: state,
                          onPressed: () => _onPrimary(state),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  final bool enabled;

  const _Header({required this.onBack, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
      child: Row(
        spacing: 12.w,
        children: [
          Opacity(
            opacity: enabled ? 1 : 0.5,
            child: CircleIconButton(
              icon: isRtl
                  ? SolarIconsOutline.arrowRight
                  : SolarIconsOutline.arrowLeft,
              onTap: enabled ? onBack : () {},
            ),
          ),
          Expanded(
            child: Text(
              strings.checkoutTitle,
              style: AppTextStyles.cardTitle(
                context,
              ).copyWith(fontSize: 20.sp, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final CheckoutState state;
  final VoidCallback onPressed;

  const _BottomBar({required this.state, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final isConfirm = state.step == CheckoutStep.confirm;

    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 14.h, 24.w, 14.h),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: Row(
        spacing: 16.w,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.total,
                style: AppTextStyles.caption(
                  context,
                ).copyWith(fontSize: 12.sp, color: palette.textSecondary),
              ),
              Text(
                strings.priceLabel(state.total),
                style: AppTextStyles.cardTitle(context).copyWith(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: palette.brand,
                ),
              ),
            ],
          ),
          Expanded(
            child: AppButton(
              label: isConfirm ? strings.confirmOrder : strings.continueLabel,
              onPressed: onPressed,
              isLoading: state.isSubmitting,
              height: 52.h,
              backgroundColor: palette.brand,
              foregroundColor: palette.onBrand,
            ),
          ),
        ],
      ),
    );
  }
}
