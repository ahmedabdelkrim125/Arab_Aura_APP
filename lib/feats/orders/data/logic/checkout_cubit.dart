import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../cart/data/logic/cart_cubit.dart';
import '../models/checkout_args.dart';
import '../models/create_order_request.dart';
import '../models/shipping_address.dart';
import '../models/shipping_type.dart';
import '../repo/orders_repo.dart';
import '../storage/saved_address_store.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  CheckoutCubit(this._repo, CheckoutArgs args)
    : super(CheckoutState(args: args, quantity: args.quantity));

  final OrdersRepo _repo;

  void increment() {
    if (state.canIncrement) emit(state.copyWith(quantity: state.quantity + 1));
  }

  void decrement() {
    if (state.canDecrement) emit(state.copyWith(quantity: state.quantity - 1));
  }

  void goTo(CheckoutStep step) {
    if (state.isSubmitting || state.isSuccess) return;
    emit(state.copyWith(step: step));
  }

  void next() {
    switch (state.step) {
      case CheckoutStep.review:
        goTo(CheckoutStep.address);
      case CheckoutStep.address:
        break;
      case CheckoutStep.delivery:
        goTo(CheckoutStep.confirm);
      case CheckoutStep.confirm:
        break;
    }
  }

  bool back() {
    if (state.isSubmitting) return true;
    if (state.step == CheckoutStep.review) return false;
    goTo(CheckoutStep.values[state.step.index - 1]);
    return true;
  }

  void saveAddress(ShippingAddress address) {
    emit(state.copyWith(address: address, step: CheckoutStep.delivery));
  }

  void selectShipping(ShippingType type) {
    emit(state.copyWith(shippingType: type));
  }

  void selectPayment(PaymentMethod method) {
    emit(state.copyWith(paymentMethod: method));
  }

  Future<void> submit() async {
    if (state.isSubmitting || state.isSuccess) return;

    final address = state.address;
    if (address == null) {
      goTo(CheckoutStep.address);
      return;
    }

    emit(state.copyWith(submitStatus: CheckoutSubmitStatus.submitting));

    final items = state.isCartCheckout
        ? state.cartItems
              .map(
                (item) => OrderItemRequest(
                  productId: item.productId,
                  productTitle: item.title(true),
                  brandName: item.brandName,
                  unitPrice: item.price,
                  quantity: item.quantity,
                  size: item.size,
                  color: item.color,
                ),
              )
              .toList()
        : [
            OrderItemRequest(
              productId: state.product!.id,
              productTitle: state.product!.title(true),
              brandName: state.product!.brandName,
              unitPrice: state.product!.price,
              quantity: state.quantity,
              size: state.args.size,
              color: state.args.color,
            ),
          ];

    final request = CreateOrderRequest(
      shippingType: state.shippingType,
      paymentMethod: state.paymentMethod,
      shippingAddress: address,
      items: items,
    );

    final result = await _repo.createOrder(request);
    if (isClosed) return;
    result.fold<void>(
      (failure) => emit(
        state.copyWith(
          submitStatus: CheckoutSubmitStatus.failure,
          failure: failure,
        ),
      ),
      (order) {
        SavedAddressStore.save(address);
        if (state.isCartCheckout) {
          getIt<CartCubit>().clear();
        }
        emit(
          state.copyWith(
            submitStatus: CheckoutSubmitStatus.success,
            result: order,
          ),
        );
      },
    );
  }
}
