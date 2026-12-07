import 'package:flutter_bloc/flutter_bloc.dart';

import '../repo/orders_repo.dart';
import 'customer_orders_state.dart';

/// Manages the Customer "My Shipping" orders list, filtering, and parcel code
/// lookup without storing API state inside widget `setState` calls.
class CustomerOrdersCubit extends Cubit<CustomerOrdersState> {
  CustomerOrdersCubit(this._repo) : super(const CustomerOrdersState());

  final OrdersRepo _repo;

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      _safeEmit(state.copyWith(loading: true, clearFailure: true));
    }
    final res = await _repo.getMyOrders();
    res.fold(
      (f) {
        if (!silent) {
          _safeEmit(state.copyWith(loading: false, failure: f));
        }
      },
      (list) => _safeEmit(
        state.copyWith(loading: false, orders: list, clearFailure: true),
      ),
    );
  }

  void setFilter(ShippingFilter filter) {
    if (state.filter == filter) return;
    _safeEmit(state.copyWith(filter: filter));
  }

  void setQuery(String query) {
    if (state.query == query) return;
    _safeEmit(state.copyWith(query: query));
  }

  Future<void> trackByCode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty || state.searchingParcel) return;
    _safeEmit(
      state.copyWith(
        searchingParcel: true,
        clearTracked: true,
        clearSearchFailure: true,
      ),
    );
    final res = await _repo.getOrder(code);
    res.fold(
      (f) => _safeEmit(
        state.copyWith(searchingParcel: false, searchFailure: f),
      ),
      (order) => _safeEmit(
        state.copyWith(searchingParcel: false, trackedOrder: order),
      ),
    );
  }

  void clearOneShotEvents() {
    if (state.trackedOrder != null || state.searchFailure != null) {
      _safeEmit(state.copyWith(clearTracked: true, clearSearchFailure: true));
    }
  }

  void _safeEmit(CustomerOrdersState next) {
    if (!isClosed) emit(next);
  }
}
