import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the last few search terms on the device.
class RecentSearchesStore {
  RecentSearchesStore._();

  static const String _key = 'recent_searches';
  static const int maxItems = 8;

  static Future<List<String>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getStringList(_key) ?? const <String>[];
    } catch (_) {
      return const <String>[];
    }
  }

  /// Adds [term] at the front (case-insensitive de-duplication) and returns
  /// the updated list.
  static Future<List<String>> add(String term) async {
    final value = term.trim();
    if (value.isEmpty) return read();
    final current = await read();
    final updated = <String>[
      value,
      ...current.where((item) => item.toLowerCase() != value.toLowerCase()),
    ].take(maxItems).toList();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, updated);
    } catch (_) {}
    return updated;
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}
