import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../auth/data/repo/auth_repo.dart';
import '../../../products/data/models/product_model.dart';
import '../models/cart_item.dart';
import '../storage/cart_store.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  CartCubit(this._auth) : super(const CartState());

  final AuthRepo _auth;
  String? _userId;

  Future<void> load() async {
    final user = await _auth.getSavedUser();
    final id = user?.id;
    _userId = (id == null || id.isEmpty) ? null : id;
    final userId = _userId;
    if (userId == null) {
      if (!isClosed) emit(const CartState(loaded: true));
      return;
    }
    final items = await CartStore.read(userId);
    if (isClosed) return;
    emit(CartState(items: items, loaded: true));
  }

  Future<void> add(
    ProductModel product, {
    required String size,
    required String color,
    required int quantity,
  }) async {
    if (!state.loaded) await load();
    final incoming = CartItem.fromProduct(
      product,
      size: size,
      color: color,
      quantity: quantity,
    );
    final items = List<CartItem>.of(state.items);
    final index = items.indexWhere((item) => item.key == incoming.key);
    if (index == -1) {
      items.add(
        incoming.copyWith(
          quantity: _cap(incoming.quantity, incoming.maxQuantity),
        ),
      );
    } else {
      final existing = items[index];
      items[index] = existing.copyWith(
        quantity: _cap(existing.quantity + quantity, existing.maxQuantity),
      );
    }
    await _commit(items);
  }

  Future<void> setQuantity(String key, int quantity) async {
    final items = state.items.map((item) {
      if (item.key != key) return item;
      return item.copyWith(
        quantity: _cap(quantity < 1 ? 1 : quantity, item.maxQuantity),
      );
    }).toList();
    await _commit(items);
  }

  Future<void> remove(String key) async {
    await _commit(state.items.where((item) => item.key != key).toList());
  }

  Future<void> clear() => _commit(const <CartItem>[]);

  int _cap(int value, int max) => value > max ? max : value;

  Future<void> _commit(List<CartItem> items) async {
    emit(state.copyWith(items: items, loaded: true));
    final userId = _userId;
    if (userId != null) await CartStore.write(userId, items);
  }
}
