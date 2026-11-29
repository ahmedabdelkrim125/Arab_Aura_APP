/// Matches the `shippingType` values accepted by `POST /orders`.
enum ShippingType {
  standard('standard', 50),
  express('express', 90);

  const ShippingType(this.apiValue, this.estimatedFee);

  final String apiValue;

  /// TODO(api): placeholder fee used only to render totals in the UI.
  /// The backend should return the real shipping cost / zone fee.
  final num estimatedFee;
}

/// Matches the `paymentMethod` values accepted by `POST /orders`.
enum PaymentMethod {
  cod('cod');

  const PaymentMethod(this.apiValue);

  final String apiValue;
}
