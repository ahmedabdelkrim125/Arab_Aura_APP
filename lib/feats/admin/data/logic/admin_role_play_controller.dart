import 'package:flutter/foundation.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../auth/data/repo/auth_repo.dart';

/// Tracks whether the signed-in session belongs to an Admin and which role UI
/// the Admin is currently previewing ("Role-Play").
class AdminRolePlayController extends ChangeNotifier {
  AdminRolePlayController(this._authRepo);

  final AuthRepo _authRepo;

  bool _isOriginalAdmin = false;
  String _activeRole = ApiRoles.admin;

  bool get isOriginalAdmin => _isOriginalAdmin;
  String get activeRole => _activeRole;

  Future<void> syncFromSession() async {
    final original = await _authRepo.isOriginalAdmin();
    final user = await _authRepo.getSavedUser();
    _isOriginalAdmin = original || (user?.role == ApiRoles.admin);
    if (_isOriginalAdmin) {
      if (!allRoles.contains(_activeRole)) {
        _activeRole = ApiRoles.admin;
      }
    } else {
      _activeRole = user?.role ?? ApiRoles.customer;
    }
    notifyListeners();
  }

  void switchRole(String role) {
    if (!_isOriginalAdmin || _activeRole == role) return;
    _activeRole = role;
    notifyListeners();
  }

  void resetOnLogout() {
    _isOriginalAdmin = false;
    _activeRole = ApiRoles.customer;
    notifyListeners();
  }

  static const List<String> allRoles = [
    ApiRoles.admin,
    ApiRoles.customer,
    ApiRoles.seller,
    ApiRoles.collector,
    ApiRoles.driver,
  ];
}
