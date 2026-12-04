import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/theme/app_palette.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../data/logic/checkout_cubit.dart';
import '../../data/logic/checkout_state.dart';
import '../../data/models/egypt_governorates.dart';
import '../../data/models/shipping_type.dart';
import 'checkout_common.dart';
import 'order_item_tile.dart';

class ConfirmStep extends StatelessWidget {
  final CheckoutState state;

  const ConfirmStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    final strings = AppStrings.of(context);
    final cubit = context.read<CheckoutCubit>();
    final address = state.address;
    final governorate = address == null
        ? null
        : EgyptGovernorates.byArabicName(
            address.governorate,
          )?.label(strings.isArabic);
    final shippingTitle = state.shippingType == ShippingType.express
        ? strings.shippingExpress
        : strings.shippingStandard;
    final paymentTitle = switch (state.paymentMethod) {
      PaymentMethod.cod => strings.payCod,
      PaymentMethod.wallet => strings.payWallet,
      PaymentMethod.vodafoneCash => strings.vodafoneCash,
      PaymentMethod.card => strings.payCard,
    };

    final separator = strings.isArabic ? '،' : ',';
    final secondary = AppTextStyles.cardDescription(
      context,
    ).copyWith(fontSize: 13.sp, color: palette.textSecondary);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16.h,
      children: [
        SectionTitle(title: strings.confirmOrderTitle),
        CheckoutCard(child: OrderItemTile(state: state)),
        if (address != null)
          CheckoutCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.h,
              children: [
                SectionTitle(
                  title: strings.shippingAddressTitle,
                  actionLabel: strings.edit,
                  onAction: () => cubit.goTo(CheckoutStep.address),
                ),
                Text(
                  address.fullName,
                  style: AppTextStyles.fieldLabel(context),
                ),
                Text(address.phone, style: secondary),
                Text(
                  '${governorate ?? address.governorate}$separator ${address.city}\n${address.address}',
                  style: secondary,
                ),
              ],
            ),
          ),
        CheckoutCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8.h,
            children: [
              SectionTitle(
                title: strings.deliveryMethodTitle,
                actionLabel: strings.edit,
                onAction: () => cubit.goTo(CheckoutStep.delivery),
              ),
              Text(shippingTitle, style: AppTextStyles.fieldLabel(context)),
              Text(paymentTitle, style: secondary),
            ],
          ),
        ),
        CheckoutCard(
          child: Column(
            spacing: 10.h,
            children: [
              SummaryRow(
                label: strings.subtotal,
                value: strings.priceLabel(state.subtotal),
              ),
              SummaryRow(
                label: strings.shippingFee,
                value: strings.priceLabel(state.shippingFee),
              ),
              Divider(height: 8.h, color: palette.border),
              SummaryRow(
                label: strings.total,
                value: strings.priceLabel(state.total),
                emphasized: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
