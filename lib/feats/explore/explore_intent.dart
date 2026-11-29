import 'package:flutter/foundation.dart';

/// One-way channel from other tabs to the Explore tab.
///
/// The Explore page may not be built yet when the request is made (tabs are
/// created lazily), so the request is kept as a pending flag that the page
/// consumes both on creation and whenever it is notified.
class ExploreIntent extends ChangeNotifier {
  bool _pendingFocus = false;

  /// Ask Explore to focus its search field (opens the keyboard).
  void requestFocus() {
    _pendingFocus = true;
    notifyListeners();
  }

  bool consumeFocus() {
    final pending = _pendingFocus;
    _pendingFocus = false;
    return pending;
  }
}
