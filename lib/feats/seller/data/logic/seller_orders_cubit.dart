import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failure.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repo/orders_repo.dart';
import '../repo/seller_repo.dart';
import 'seller_orders_state.dart';

/// Loads and manages the seller's brand orders from `GET /seller/orders`.
class SellerOrdersCubit extends Cubit<SellerOrdersState> {
  SellerOrdersCubit(this._sellerRepo, this._ordersRepo)
    : super(const SellerOrdersState());

  final SellerRepo _sellerRepo;
  final OrdersRepo _ordersRepo;

  int _rank(String status) {
    final index = OrderModel.pipeline.indexOf(status);
    return index == -1 ? OrderModel.pipeline.length : index;
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _safeEmit(state.copyWith(loading: true, clearFailure: true));
    }

    final res = await _sellerRepo.getOrders();
    if (isClosed) return;

    res.fold(
      (f) {
        if (!silent) {
          _safeEmit(state.copyWith(loading: false, failure: f));
        }
      },
      (list) {
        final sorted = List<OrderModel>.of(list)
          ..sort((a, b) {
            final byStatus = _rank(a.status).compareTo(_rank(b.status));
            if (byStatus != 0) return byStatus;
            final aDate = a.createdAt;
            final bDate = b.createdAt;
            if (aDate == null || bDate == null) return 0;
            return bDate.compareTo(aDate);
          });
        _safeEmit(
          state.copyWith(loading: false, orders: sorted, clearFailure: true),
        );
      },
    );
  }

  void setFilter(SellerOrderFilter filter) {
    if (state.filter == filter) return;
    _safeEmit(state.copyWith(filter: filter));
  }

  Future<void> confirmForHub(OrderModel order) async {
    if (state.updatingOrderId != null) return;
    _safeEmit(
      state.copyWith(
        updatingOrderId: order.id,
        clearActionFailure: true,
        clearUpdatedOrderNumber: true,
      ),
    );

    final steps = order.status == 'pending'
        ? const ['processing', 'ready_for_collection']
        : const ['ready_for_collection'];

    Failure? failure;
    for (final status in steps) {
      final res = await _ordersRepo.updateOrderStatus(
        order.lookupId,
        status: status,
      );
      if (isClosed) return;
      failure = res.fold<Failure?>((f) => f, (_) => null);
      if (failure != null) break;
    }

    if (failure != null) {
      _safeEmit(
        state.copyWith(clearUpdatingId: true, actionFailure: failure),
      );
      return;
    }

    _safeEmit(
      state.copyWith(
        clearUpdatingId: true,
        updatedOrderNumber: order.orderNumber,
      ),
    );
    await load(silent: true);
  }

  void clearEvents() {
    if (state.actionFailure != null || state.updatedOrderNumber != null) {
      _safeEmit(
        state.copyWith(
          clearActionFailure: true,
          clearUpdatedOrderNumber: true,
        ),
      );
    }
  }

  void _safeEmit(SellerOrdersState next) {
    if (!isClosed) emit(next);
  }
}
