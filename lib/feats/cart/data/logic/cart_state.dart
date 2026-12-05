import '../models/cart_item.dart';

class CartState {
  const CartState({this.items = const <CartItem>[], this.loaded = false});

  final List<CartItem> items;
  final bool loaded;

  bool get isEmpty => items.isEmpty;

  int get count => items.fold<int>(0, (sum, item) => sum + item.quantity);

  num get subtotal => items.fold<num>(0, (sum, item) => sum + item.lineTotal);

  CartState copyWith({List<CartItem>? items, bool? loaded}) {
    return CartState(items: items ?? this.items, loaded: loaded ?? this.loaded);
  }
}
