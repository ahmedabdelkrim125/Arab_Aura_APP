import 'package:arab_ora_app/core/network/api_endpoints.dart';
import 'package:arab_ora_app/core/network/api_result.dart';
import 'package:arab_ora_app/core/routing/app_routes.dart';
import 'package:arab_ora_app/feats/admin/data/logic/admin_role_play_controller.dart';
import 'package:arab_ora_app/feats/admin/data/models/admin_models.dart';
import 'package:arab_ora_app/feats/ai/data/models/ai_models.dart';
import 'package:arab_ora_app/feats/auth/data/models/user_model.dart';
import 'package:arab_ora_app/feats/auth/data/repo/auth_repo.dart';
import 'package:arab_ora_app/feats/collector/data/models/hub_models.dart';
import 'package:arab_ora_app/feats/driver/data/models/driver_models.dart';
import 'package:arab_ora_app/feats/orders/data/models/order_model.dart';
import 'package:arab_ora_app/feats/seller/data/models/seller_models.dart';
import 'package:arab_ora_app/feats/wallet/data/models/wallet_models.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepo implements AuthRepo {
  _FakeAuthRepo({required this.admin});
  final bool admin;

  @override
  Future<bool> isOriginalAdmin() async => admin;

  @override
  Future<UserModel?> getSavedUser() async => UserModel(
    id: '1',
    name: 'Admin User',
    username: 'admin',
    email: 'admin@aura.com',
    role: admin ? ApiRoles.admin : ApiRoles.customer,
    phone: '01000000000',
    walletBalance: 100,
    profileCompleted: true,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<ApiResult<UserModel>>.error(UnimplementedError());
}

void main() {
  test('AppRoutes.homeForRole maps all 5 backend roles', () {
    expect(AppRoutes.homeForRole('customer'), AppRoutes.customerHome);
    expect(AppRoutes.homeForRole('seller'), AppRoutes.merchantHome);
    expect(AppRoutes.homeForRole('collector'), AppRoutes.collectorHome);
    expect(AppRoutes.homeForRole('driver'), AppRoutes.courierHome);
    expect(AppRoutes.homeForRole('admin'), AppRoutes.adminHome);
    expect(AppRoutes.homeForRole('ADMIN'), AppRoutes.adminHome);
  });

  test(
    'AdminRolePlayController switches roles only for admin and resets on logout',
    () async {
      final adminCtrl = AdminRolePlayController(_FakeAuthRepo(admin: true));
      await adminCtrl.syncFromSession();
      expect(adminCtrl.isOriginalAdmin, isTrue);
      expect(adminCtrl.activeRole, ApiRoles.admin);

      adminCtrl.switchRole(ApiRoles.seller);
      expect(adminCtrl.activeRole, ApiRoles.seller);

      adminCtrl.resetOnLogout();
      expect(adminCtrl.isOriginalAdmin, isFalse);
      expect(adminCtrl.activeRole, ApiRoles.customer);

      final custCtrl = AdminRolePlayController(_FakeAuthRepo(admin: false));
      await custCtrl.syncFromSession();
      expect(custCtrl.isOriginalAdmin, isFalse);
      custCtrl.switchRole(ApiRoles.admin);
      expect(custCtrl.activeRole, ApiRoles.customer);
    },
  );

  test('Domain models parse real backend payloads cleanly', () {
    final order = OrderModel.fromJson({
      '_id': 'ord1',
      'orderNumber': 'ORD-2200',
      'customerName': 'أحمد',
      'totalAmount': 1525,
      'status': 'out_for_delivery',
      'otpCode': '4074',
      'hub': {'nameAr': 'مركز أكتوبر', 'code': 'HUB-OCT-01'},
      'items': [
        {
          'product': 'p1',
          'productTitle': 'تيشيرت بولو',
          'unitPrice': 450,
          'quantity': 2,
          'size': 'L',
          'color': 'كحلي',
        },
      ],
    });
    expect(order.orderNumber, 'ORD-2200');
    expect(order.otpCode, '4074');
    expect(order.hubCode, 'HUB-OCT-01');
    expect(order.items.length, 1);

    final wallet = WalletSummary.fromJson({'balance': 250, 'transactions': []});
    expect(wallet.balance, 250);

    final seller = SellerMetrics.fromJson({
      'grossSales': 10110,
      'netSales': 9301,
      'unitsSold': 20,
      'conversionRate': '3.8%',
      'brandName': 'Town Team',
    });
    expect(seller.brandName, 'Town Team');
    expect(seller.netSales, 9301);

    final hub = HubMetrics.fromJson({
      'totalHandled': 8,
      'hubCapacityUsed': '95%',
    });
    expect(hub.totalHandled, 8);

    final driver = DriverMetrics.fromJson({
      'earnedDeliveryFees': 150,
      'successRate': '98%',
      'rating': '4.9',
    });
    expect(driver.earnedDeliveryFees, 150);

    final stats = AdminStats.fromJson({
      'totalUsers': 20,
      'totalRevenue': 11280,
      'platformCommission': 902,
    });
    expect(stats.totalUsers, 20);
    expect(stats.platformCommission, 902);

    final aiRec = AiRecognizeResult.fromJson({
      'objectName': 'Polo Shirt',
      'confidencePercent': '96.2%',
      'inferenceTimeMs': 139,
      'detectedLabels': ['Polo Shirt'],
      'relatedProducts': [],
    });
    expect(aiRec.objectName, 'Polo Shirt');

    final aiTry = AiVirtualTryOnResult.fromJson({
      'fitScore': '98.6%',
      'recommendedSize': 'L',
      'bodyMetrics': {'bmi': '24.0', 'bmiCategory': 'وزن مثالي'},
      'skinToneHarmony': {'verdictAr': 'ممتاز'},
      'completeOutfitLook': [],
    });
    expect(aiTry.recommendedSize, 'L');

    final aiMetrics = AiModelMetrics.fromJson({
      'model': {'name': 'ResNet-50', 'embeddingDim': 2048},
      'testMetrics': {
        'accuracyPercent': 82.33,
        'top3AccuracyPercent': 97,
        'macroF1Percent': 81.53,
      },
      'inferenceLatency': {'meanMs': 211.36},
      'visualSimilarityMetrics': {'top5VisualSearchRecall': 0.94},
    });
    expect(aiMetrics.accuracyPercent, 82.33);
    expect(aiMetrics.recall5Percent, closeTo(94.0, 0.01));

    final trackedOrder = OrderModel.fromJson({
      '_id': 'ord2',
      'orderNumber': 'ORD-2200',
      'deliveryLat': 30.5593,
      'deliveryLng': 31.0105,
      'hub': {
        'nameAr': 'مركز أكتوبر',
        'code': 'HUB-OCT-01',
        'latitude': 29.9723,
        'longitude': 30.9412,
      },
      'driver': 'drv1',
      'driverName': 'أحمد',
    });
    expect(trackedOrder.destinationLocation?.latitude, closeTo(30.5593, 0.0001));
    expect(trackedOrder.destinationLocation?.longitude, closeTo(31.0105, 0.0001));
    expect(trackedOrder.hubLocation?.latitude, closeTo(29.9723, 0.0001));
    expect(trackedOrder.driverId, 'drv1');

    final pkg = HubPackage.fromJson({
      'packageId': 'PKG-OCT-7701',
      'status': 'out_for_delivery',
      'ordersCount': 1,
      'orders': [
        {'driverName': 'الكابتن أحمد محمود'},
      ],
    });
    expect(pkg.packageId, 'PKG-OCT-7701');
    expect(pkg.driverName, 'الكابتن أحمد محمود');

    final driverUser = UserModel.fromJson({
      '_id': 'drv1',
      'name': 'الكابتن',
      'username': 'driver',
      'email': 'driver@aura.com',
      'role': 'driver',
      'phone': '010',
      'currentLat': 30.0074,
      'currentLng': 30.9733,
      'isOnline': true,
    });
    expect(driverUser.currentLat, closeTo(30.0074, 0.0001));
    expect(driverUser.currentLng, closeTo(30.9733, 0.0001));
    expect(driverUser.isOnline, isTrue);
  });
}
