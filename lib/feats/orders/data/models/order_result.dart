class OrderResult {
  const OrderResult({this.orderNumber});

  /// Parsed defensively: the response shape of `POST /orders` isn't pinned
  /// down yet, so accept `{data: {order: {...}}}`, `{data: {...}}` or `{...}`.
  factory OrderResult.fromJson(dynamic json) {
    final root = json is Map<String, dynamic> ? json : <String, dynamic>{};
    final data = root['data'];
    final source = data is Map<String, dynamic> ? data : root;
    final nested = source['order'];
    final order = nested is Map<String, dynamic> ? nested : source;
    final raw = order['orderNumber'] ?? order['_id'] ?? order['id'];
    return OrderResult(orderNumber: raw?.toString());
  }

  final String? orderNumber;
}
