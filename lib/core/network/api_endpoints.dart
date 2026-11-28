class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://arab-aura.vercel.app/api';

  static const String health = '/health';

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String google = '/auth/google';
  static const String profile = '/auth/profile';
  static const String deviceToken = '/auth/device-token';

  static const String products = '/products';
  static const String productDetails = '/products/{id}';
  static const String productCategories = '/products/categories';

  static const String orders = '/orders';
  static const String myOrders = '/orders/my-orders';
  static const String verifyOrderOtp = '/orders/{orderId}/verify-otp';

  static const String driverDeliveries = '/driver/deliveries';
  static const String driverLocation = '/driver/location';

  static const String aiProductInsights = '/ai/product-insights';
}

class ApiHeaders {
  ApiHeaders._();

  static const String authorization = 'Authorization';
  static const String contentType = 'Content-Type';
  static const String accept = 'Accept';
  static const String acceptLanguage = 'Accept-Language';
  static const String bearerPrefix = 'Bearer ';
  static const String json = 'application/json';
}

class ApiQueries {
  ApiQueries._();

  static const String page = 'page';
  static const String limit = 'limit';
  static const String category = 'category';
  static const String search = 'search';
}

class ApiPaths {
  ApiPaths._();

  static const String id = 'id';
  static const String orderId = 'orderId';
}

class ApiRoles {
  ApiRoles._();

  static const String customer = 'customer';
  static const String seller = 'seller';
  static const String collector = 'collector';
  static const String driver = 'driver';
  static const String admin = 'admin';
}

class ApiDeviceTypes {
  ApiDeviceTypes._();

  static const String android = 'android';
  static const String ios = 'ios';
}
