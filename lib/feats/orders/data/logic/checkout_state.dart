import '../../../../core/errors/failure.dart';
import '../../../cart/data/models/cart_item.dart';
import '../../../products/data/models/product_model.dart';
import '../../../products/data/models/product_options.dart';
import '../models/checkout_args.dart';
import '../models/order_result.dart';
import '../models/shipping_address.dart';
import '../models/shipping_type.dart';

enum CheckoutStep { review, address, delivery, confirm }

enum CheckoutSubmitStatus { idle, submitting, success, failure }

class CheckoutState {
  const CheckoutState({
    required this.args,
    required this.quantity,
    this.step = CheckoutStep.review,
    this.address,
    this.shippingType = ShippingType.standard,
    this.paymentMethod = PaymentMethod.cod,
    this.submitStatus = CheckoutSubmitStatus.idle,
    this.result,
    this.failure,
  });

  final CheckoutArgs args;
  final int quantity;
  final CheckoutStep step;
  final ShippingAddress? address;
  final ShippingType shippingType;
  final PaymentMethod paymentMethod;
  final CheckoutSubmitStatus submitStatus;
  final OrderResult? result;
  final Failure? failure;

  bool get isCartCheckout => args.isCartCheckout;
  List<CartItem> get cartItems => args.cartItems ?? const <CartItem>[];
  ProductModel? get product => args.product;

  bool get isSubmitting => submitStatus == CheckoutSubmitStatus.submitting;
  bool get isSuccess => submitStatus == CheckoutSubmitStatus.success;
  bool get canIncrement =>
      !isCartCheckout &&
      product != null &&
      quantity < product!.maxOrderQuantity;
  bool get canDecrement => !isCartCheckout && quantity > 1;

  num get subtotal {
    if (isCartCheckout) {
      return cartItems.fold<num>(0, (sum, item) => sum + item.lineTotal);
    }
    return (product?.price ?? 0) * quantity;
  }

  num get shippingFee => shippingType.estimatedFee;
  num get total => subtotal + shippingFee;

  CheckoutState copyWith({
    int? quantity,
    CheckoutStep? step,
    ShippingAddress? address,
    ShippingType? shippingType,
    PaymentMethod? paymentMethod,
    CheckoutSubmitStatus? submitStatus,
    OrderResult? result,
    Failure? failure,
  }) {
    return CheckoutState(
      args: args,
      quantity: quantity ?? this.quantity,
      step: step ?? this.step,
      address: address ?? this.address,
      shippingType: shippingType ?? this.shippingType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      submitStatus: submitStatus ?? this.submitStatus,
      result: result ?? this.result,
      failure: failure ?? this.failure,
    );
  }
}
