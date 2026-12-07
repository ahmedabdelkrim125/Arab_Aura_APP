import '../../../../core/errors/failure.dart';
import '../models/order_model.dart';

enum ShippingFilter { all, transit, process, delivered }

class CustomerOrdersState {
  const CustomerOrdersState({
    this.loading = true,
    this.searchingParcel = false,
    this.orders = const [],
    this.filter = ShippingFilter.all,
    this.query = '',
    this.failure,
    this.trackedOrder,
    this.searchFailure,
  });

  final bool loading;
  final bool searchingParcel;
  final List<OrderModel> orders;
  final ShippingFilter filter;
  final String query;
  final Failure? failure;

  /// One-shot result of a manual order-number lookup; cleared after navigation.
  final OrderModel? trackedOrder;
  final Failure? searchFailure;

  bool matchesFilter(OrderModel o, ShippingFilter f) {
    return switch (f) {
      ShippingFilter.all => true,
      ShippingFilter.transit => o.status == 'out_for_delivery',
      ShippingFilter.process =>
        o.status != 'out_for_delivery' &&
            o.status != 'delivered' &&
            o.status != 'returned',
      ShippingFilter.delivered => o.status == 'delivered',
    };
  }

  int countFor(ShippingFilter f) =>
      orders.where((o) => matchesFilter(o, f)).length;

  List<OrderModel> get filteredOrders {
    final q = query.trim().toLowerCase();
    return orders.where((o) {
      if (!matchesFilter(o, filter)) return false;
      if (q.isEmpty) return true;
      if (o.orderNumber.toLowerCase().contains(q)) return true;
      if (o.city.toLowerCase().contains(q) ||
          o.governorate.toLowerCase().contains(q)) {
        return true;
      }
      return o.items.any((i) => i.productTitle.toLowerCase().contains(q));
    }).toList();
  }

  CustomerOrdersState copyWith({
    bool? loading,
    bool? searchingParcel,
    List<OrderModel>? orders,
    ShippingFilter? filter,
    String? query,
    Failure? failure,
    bool clearFailure = false,
    OrderModel? trackedOrder,
    bool clearTracked = false,
    Failure? searchFailure,
    bool clearSearchFailure = false,
  }) {
    return CustomerOrdersState(
      loading: loading ?? this.loading,
      searchingParcel: searchingParcel ?? this.searchingParcel,
      orders: orders ?? this.orders,
      filter: filter ?? this.filter,
      query: query ?? this.query,
      failure: clearFailure ? null : (failure ?? this.failure),
      trackedOrder: clearTracked ? null : (trackedOrder ?? this.trackedOrder),
      searchFailure: clearSearchFailure
          ? null
          : (searchFailure ?? this.searchFailure),
    );
  }
}
