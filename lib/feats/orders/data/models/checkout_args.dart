import '../../../cart/data/models/cart_item.dart';
import '../../../products/data/models/product_model.dart';

/// What the product page or cart hands over to the checkout flow.
class CheckoutArgs {
  const CheckoutArgs({
    this.product,
    this.size = '',
    this.color = '',
    this.quantity = 1,
    this.cartItems,
  });

  factory CheckoutArgs.fromCart(List<CartItem> items) {
    return CheckoutArgs(cartItems: List<CartItem>.unmodifiable(items));
  }

  final ProductModel? product;
  final String size;
  final String color;
  final int quantity;
  final List<CartItem>? cartItems;

  bool get isCartCheckout => cartItems != null && cartItems!.isNotEmpty;
}
