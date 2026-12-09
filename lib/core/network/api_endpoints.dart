class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://arab-aura.vercel.app/api';

  static const String health = '/health';

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String google = '/auth/google';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyOtp = '/auth/verify-otp';
  static const String resetPassword = '/auth/reset-password';
  static const String me = '/auth/me';
  static const String profile = '/auth/profile';
  static const String deviceToken = '/auth/device-token';
  static const String refreshToken = '/auth/refresh-token';
  static const String logout = '/auth/logout';

  static const String products = '/products';
  static const String productDetails = '/products/{id}';
  static const String productReviews = '/products/{id}/reviews';
  static const String productCategories = '/products/categories';

  static const String orders = '/orders';
  static const String myOrders = '/orders/my-orders';
  static const String orderDetails = '/orders/{orderId}';
  static const String orderStatus = '/orders/{orderId}/status';
  static const String verifyOrderOtp = '/orders/{orderId}/verify-otp';

  static const String myWallet = '/wallet/my-wallet';
  static const String walletDeposit = '/wallet/deposit';
  static const String walletWithdraw = '/wallet/withdraw';

  static const String sellerMetrics = '/seller/metrics';
  static const String sellerOrders = '/seller/orders';
  static const String sellerProducts = '/seller/products';
  static const String sellerScrapeSocial = '/seller/scrape-social';

  static const String hubs = '/hubs';
  static const String hubMetrics = '/hubs/metrics';
  static const String collectorOrders = '/hubs/collector/orders';
  static const String hubsConsolidate = '/hubs/consolidate';
  static const String hubsAssignDriver = '/hubs/assign-driver';
  static const String hubPackages = '/hubs/{hubCode}/packages';

  static const String driverDeliveries = '/driver/deliveries';
  static const String driverMetrics = '/driver/metrics';
  static const String driverLocation = '/driver/location';

  static const String aiProductInsights = '/ai/product-insights';
  static const String aiVirtualTryOn = '/ai/virtual-tryon';
  static const String aiMarketAssistant = '/ai/market-assistant';
  static const String aiGeneratePost = '/ai/generate-post';
  static const String aiRecognizeObject = '/ai/recognize-object';
  static const String aiCheckDuplicate = '/ai/check-duplicate';
  static const String aiModelMetrics = '/ai/model-metrics';

  static const String adminStats = '/admin/stats';
  static const String adminAnalytics = '/admin/analytics';
  static const String adminUsers = '/admin/users';
  static const String adminOrders = '/admin/orders';
  static const String adminBrands = '/admin/brands';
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
