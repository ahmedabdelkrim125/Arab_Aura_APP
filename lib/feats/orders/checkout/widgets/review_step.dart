import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arab_ora_app/core/const/app_text_styles.dart';
import 'package:arab_ora_app/core/localization/app_strings.dart';
import 'package:arab_ora_app/core/utils/responsive_extension.dart';

import '../../../products/widgets/quantity_stepper.dart';
import '../../data/logic/checkout_cubit.dart';
import '../../data/logic/checkout_state.dart';
import 'checkout_common.dart';
import 'order_item_tile.dart';

class ReviewStep extends StatelessWidget {
  final CheckoutState state;

  const ReviewStep({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final cubit = context.read<CheckoutCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16.h,
      children: [
        SectionTitle(title: strings.reviewOrderTitle),
        CheckoutCard(child: OrderItemTile(state: state)),
        if (!state.isCartCheckout)
          CheckoutCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  strings.quantity,
                  style: AppTextStyles.fieldLabel(context),
                ),
                QuantityStepper(
                  value: state.quantity,
                  onIncrement: state.canIncrement ? cubit.increment : null,
                  onDecrement: state.canDecrement ? cubit.decrement : null,
                ),
              ],
            ),
          ),
        CheckoutCard(
          child: SummaryRow(
            label: strings.subtotal,
            value: strings.priceLabel(state.subtotal),
          ),
        ),
      ],
    );
  }
}
