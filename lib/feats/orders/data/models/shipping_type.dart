/// Matches the `shippingType` values accepted by `POST /orders`.
enum ShippingType {
  standard('standard', 35),
  express('express', 60);

  const ShippingType(this.apiValue, this.estimatedFee);

  final String apiValue;
  final num estimatedFee;
}

/// Matches the `paymentMethod` values accepted by `POST /orders`.
enum PaymentMethod {
  cod('cod'),
  wallet('wallet'),
  vodafoneCash('vodafone_cash'),
  card('card');

  const PaymentMethod(this.apiValue);

  final String apiValue;
}
