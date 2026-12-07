import '../../../../core/errors/failure.dart';
import '../../../orders/data/models/order_model.dart';

enum SellerOrderFilter {
  all,
  pendingReview,
  readyForHub,
  inHub,
  inTransit,
  delivered,
}

class SellerOrdersState {
  const SellerOrdersState({
    this.loading = true,
    this.orders = const [],
    this.filter = SellerOrderFilter.all,
    this.updatingOrderId,
    this.failure,
    this.actionFailure,
    this.updatedOrderNumber,
  });

  final bool loading;
  final List<OrderModel> orders;
  final SellerOrderFilter filter;
  final String? updatingOrderId;
  final Failure? failure;
  final Failure? actionFailure;
  final String? updatedOrderNumber;

  bool matchesFilter(OrderModel o, SellerOrderFilter f) {
    return switch (f) {
      SellerOrderFilter.all => true,
      SellerOrderFilter.pendingReview =>
        o.status == 'pending' || o.status == 'processing',
      SellerOrderFilter.readyForHub => o.status == 'ready_for_collection',
      SellerOrderFilter.inHub => o.status == 'collected_in_hub',
      SellerOrderFilter.inTransit => o.status == 'out_for_delivery',
      SellerOrderFilter.delivered => o.status == 'delivered',
    };
  }

  int countFor(SellerOrderFilter f) =>
      orders.where((o) => matchesFilter(o, f)).length;

  int get pendingReviewCount => countFor(SellerOrderFilter.pendingReview);

  num get totalRevenue =>
      orders.fold<num>(0, (sum, o) => sum + o.totalAmount);

  List<OrderModel> get filteredOrders =>
      orders.where((o) => matchesFilter(o, filter)).toList();

  SellerOrdersState copyWith({
    bool? loading,
    List<OrderModel>? orders,
    SellerOrderFilter? filter,
    String? updatingOrderId,
    bool clearUpdatingId = false,
    Failure? failure,
    bool clearFailure = false,
    Failure? actionFailure,
    bool clearActionFailure = false,
    String? updatedOrderNumber,
    bool clearUpdatedOrderNumber = false,
  }) {
    return SellerOrdersState(
      loading: loading ?? this.loading,
      orders: orders ?? this.orders,
      filter: filter ?? this.filter,
      updatingOrderId: clearUpdatingId
          ? null
          : (updatingOrderId ?? this.updatingOrderId),
      failure: clearFailure ? null : (failure ?? this.failure),
      actionFailure: clearActionFailure
          ? null
          : (actionFailure ?? this.actionFailure),
      updatedOrderNumber: clearUpdatedOrderNumber
          ? null
          : (updatedOrderNumber ?? this.updatedOrderNumber),
    );
  }
}
