import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shipping_address.dart';

/// Remembers the last shipping address so the next checkout is pre-filled.
class SavedAddressStore {
  SavedAddressStore._();

  static const String _key = 'last_shipping_address';

  static Future<ShippingAddress?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return null;
      return ShippingAddress.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(ShippingAddress address) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(address.toJson()));
    } catch (_) {}
  }
}
