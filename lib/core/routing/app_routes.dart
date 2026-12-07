import '../network/api_endpoints.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String roleSelection = '/role-selection';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String customerSignup = '/signup/customer';
  static const String collectorSignup = '/signup/collector';
  static const String courierSignup = '/signup/courier';
  static const String customerHome = '/home/customer';
  static const String merchantHome = '/home/merchant';
  static const String collectorHome = '/home/collector';
  static const String courierHome = '/home/courier';
  static const String adminHome = '/home/admin';
  static const String productDetails = '/product-details';
  static const String checkout = '/checkout';
  static const String wallet = '/wallet';

  static String homeForRole(String role) {
    return switch (role.toLowerCase()) {
      ApiRoles.customer => customerHome,
      ApiRoles.seller => merchantHome,
      ApiRoles.collector => collectorHome,
      ApiRoles.driver => courierHome,
      ApiRoles.admin => adminHome,
      _ => login,
    };
  }
}
