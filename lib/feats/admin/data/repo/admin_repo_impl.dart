import 'package:dio/dio.dart';
import '../../../../core/network/api_caller.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_result.dart';
import '../../../auth/data/models/user_model.dart';
import '../../../orders/data/models/order_model.dart';
import '../models/admin_models.dart';
import 'admin_repo.dart';

class AdminRepoImpl implements AdminRepo {
  AdminRepoImpl(this._dio, this._caller);

  final Dio _dio;
  final ApiCaller _caller;

  Map<String, dynamic> _map(dynamic data) {
    final root = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final inner = root['data'];
    return inner is Map<String, dynamic> ? inner : const <String, dynamic>{};
  }

  List<Map<String, dynamic>> _list(dynamic data) {
    final root = data is Map<String, dynamic>
        ? data
        : const <String, dynamic>{};
    final raw = root['data'];
    if (raw is! List) return const [];
    return raw.whereType<Map<String, dynamic>>().toList();
  }

  @override
  Future<ApiResult<AdminStats>> getStats() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.adminStats);
      return AdminStats.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<AdminAnalytics>> getAnalytics() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.adminAnalytics);
      return AdminAnalytics.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<List<UserModel>>> getUsers() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.adminUsers);
      return _list(res.data).map(UserModel.fromJson).toList();
    });
  }

  @override
  Future<ApiResult<UserModel>> createUser({
    required String name,
    required String email,
    required String phone,
    required String role,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.adminUsers,
        data: {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'phone': phone.trim(),
          'role': role,
        },
      );
      return UserModel.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<UserModel>> updateUser(
    String userId, {
    String? status,
    String? role,
  }) {
    return _caller.call(() async {
      final res = await _dio.patch<dynamic>(
        '${ApiEndpoints.adminUsers}/${Uri.encodeComponent(userId)}',
        data: {
          if (status != null) 'status': status,
          if (role != null) 'role': role,
        },
      );
      return UserModel.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<void>> deleteUser(String userId) {
    return _caller.call(() async {
      await _dio.delete<dynamic>(
        '${ApiEndpoints.adminUsers}/${Uri.encodeComponent(userId)}',
      );
    });
  }

  @override
  Future<ApiResult<List<OrderModel>>> getOrders() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.adminOrders);
      return _list(res.data).map(OrderModel.fromJson).toList();
    });
  }

  @override
  Future<ApiResult<OrderModel>> updateOrder(
    String orderId, {
    String? status,
    String? address,
  }) {
    return _caller.call(() async {
      final res = await _dio.put<dynamic>(
        '${ApiEndpoints.adminOrders}/${Uri.encodeComponent(orderId)}',
        data: {
          if (status != null) 'status': status,
          if (address != null && address.trim().isNotEmpty)
            'address': address.trim(),
        },
      );
      return OrderModel.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<void>> deleteOrder(String orderId) {
    return _caller.call(() async {
      await _dio.delete<dynamic>(
        '${ApiEndpoints.adminOrders}/${Uri.encodeComponent(orderId)}',
      );
    });
  }

  @override
  Future<ApiResult<List<AdminBrand>>> getBrands() {
    return _caller.call(() async {
      final res = await _dio.get<dynamic>(ApiEndpoints.adminBrands);
      return _list(res.data).map(AdminBrand.fromJson).toList();
    });
  }

  @override
  Future<ApiResult<AdminBrand>> createBrand({
    required String storeName,
    required String contractType,
    required String commissionRate,
  }) {
    return _caller.call(() async {
      final res = await _dio.post<dynamic>(
        ApiEndpoints.adminBrands,
        data: {
          'storeName': storeName.trim(),
          'contractType': contractType.trim(),
          'commissionRate': commissionRate.trim(),
        },
      );
      return AdminBrand.fromJson(_map(res.data));
    });
  }

  @override
  Future<ApiResult<AdminBrand>> updateBrandStatus(
    String brandId,
    String status,
  ) {
    return _caller.call(() async {
      final res = await _dio.patch<dynamic>(
        '${ApiEndpoints.adminBrands}/${Uri.encodeComponent(brandId)}/status',
        data: {'status': status},
      );
      return AdminBrand.fromJson(_map(res.data));
    });
  }
}
