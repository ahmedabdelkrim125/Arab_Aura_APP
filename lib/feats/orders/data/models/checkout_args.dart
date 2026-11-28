import '../../../products/data/models/product_model.dart';

/// What the product page hands over to the checkout flow.
class CheckoutArgs {
  const CheckoutArgs({
    required this.product,
    required this.size,
    required this.color,
    required this.quantity,
  });

  final ProductModel product;
  final String size;

  /// The option's API value (not the localized label).
  final String color;
  final int quantity;
}
