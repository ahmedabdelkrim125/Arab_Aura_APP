import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';

class CartStore {
  CartStore._();

  static String _key(String userId) => 'cart_items_$userId';

  static Future<List<CartItem>> read(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(userId));
      if (raw == null) return const <CartItem>[];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const <CartItem>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(CartItem.fromJson)
          .where((item) => item.productId.isNotEmpty)
          .toList();
    } catch (_) {
      return const <CartItem>[];
    }
  }

  static Future<void> write(String userId, List<CartItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key(userId),
        jsonEncode(items.map((item) => item.toJson()).toList()),
      );
    } catch (_) {}
  }
}
