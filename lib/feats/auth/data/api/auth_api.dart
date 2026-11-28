import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/message_response.dart';
import '../models/auth_requests.dart';
import '../models/auth_response.dart';

part 'auth_api.g.dart';

@RestApi()
abstract class AuthApi {
  factory AuthApi(Dio dio, {String? baseUrl}) = _AuthApi;

  @POST(ApiEndpoints.register)
  Future<AuthResponse> register(@Body() RegisterRequest body);

  @POST(ApiEndpoints.login)
  Future<AuthResponse> login(@Body() LoginRequest body);

  @GET(ApiEndpoints.me)
  Future<UserResponse> me();

  @PUT(ApiEndpoints.deviceToken)
  Future<MessageResponse> registerDeviceToken(@Body() DeviceTokenRequest body);
}
