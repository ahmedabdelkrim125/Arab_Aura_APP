import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../data/logic/checkout_cubit.dart';
import '../../data/logic/checkout_state.dart';
import '../../data/models/shipping_type.dart';
import 'checkout_common.dart';

class DeliveryStep extends StatelessWidget {
  final CheckoutState state;

  const DeliveryStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final cubit = context.read<CheckoutCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12.h,
      children: [
        SectionTitle(title: strings.deliveryMethodTitle),
        OptionTile(
          icon: SolarIconsOutline.box,
          title: strings.shippingStandard,
          subtitle: strings.shippingStandardEta,
          trailing: strings.priceLabel(ShippingType.standard.estimatedFee),
          selected: state.shippingType == ShippingType.standard,
          onTap: () => cubit.selectShipping(ShippingType.standard),
        ),
        OptionTile(
          icon: SolarIconsOutline.delivery,
          title: strings.shippingExpress,
          subtitle: strings.shippingExpressEta,
          trailing: strings.priceLabel(ShippingType.express.estimatedFee),
          selected: state.shippingType == ShippingType.express,
          onTap: () => cubit.selectShipping(ShippingType.express),
        ),
        SizedBox(height: 8.h),
        SectionTitle(title: strings.paymentMethodTitle),
        OptionTile(
          icon: SolarIconsOutline.banknote,
          title: strings.payCod,
          subtitle: strings.payCodHint,
          selected: state.paymentMethod == PaymentMethod.cod,
          onTap: () => cubit.selectPayment(PaymentMethod.cod),
        ),
        OptionTile(
          icon: SolarIconsOutline.wallet,
          title: strings.payWallet,
          subtitle: strings.payWalletHint,
          selected: state.paymentMethod == PaymentMethod.wallet,
          onTap: () => cubit.selectPayment(PaymentMethod.wallet),
        ),
        OptionTile(
          icon: SolarIconsOutline.smartphone,
          title: strings.vodafoneCash,
          subtitle: strings.payVodafoneHint,
          selected: state.paymentMethod == PaymentMethod.vodafoneCash,
          onTap: () => cubit.selectPayment(PaymentMethod.vodafoneCash),
        ),
        OptionTile(
          icon: SolarIconsOutline.card,
          title: strings.payCard,
          subtitle: strings.payCardHint,
          selected: state.paymentMethod == PaymentMethod.card,
          onTap: () => cubit.selectPayment(PaymentMethod.card),
        ),
      ],
    );
  }
}
