import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage_service.dart';
import 'api_config.dart';
import 'api_endpoints.dart';
import 'interceptors/auth_interceptor.dart';
import 'interceptors/debug_body_interceptor.dart';
import 'interceptors/retry_interceptor.dart';

class DioFactory {
  DioFactory._();

  static Dio create(SecureStorageService storage) {
    final baseUri = Uri.parse(ApiEndpoints.baseUrl);
    if (baseUri.scheme != 'https') {
      throw StateError('Insecure base url: only https is allowed');
    }

    final dio = _buildBaseDio(baseUri);
    final refreshDio = _buildBaseDio(baseUri);

    dio.interceptors.addAll([
      AuthInterceptor(
        storage,
        baseUri.host,
        mainDio: dio,
        refreshDio: refreshDio,
      ),
      RetryInterceptor(dio),
      if (kDebugMode)
        LogInterceptor(
          request: true,
          requestHeader: false,
          requestBody: false,
          responseHeader: false,
          responseBody: false,
          error: true,
        ),
      if (kDebugMode) DebugBodyInterceptor(),
    ]);

    return dio;
  }

  static Dio _buildBaseDio(Uri baseUri) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        sendTimeout: ApiConfig.sendTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        responseType: ResponseType.json,
        followRedirects: false,
        maxRedirects: 0,
        receiveDataWhenStatusError: true,
        headers: {
          ApiHeaders.accept: ApiHeaders.json,
          ApiHeaders.contentType: ApiHeaders.json,
        },
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );
    _applyPinning(dio, baseUri.host);
    return dio;
  }

  static void _applyPinning(Dio dio, String expectedHost) {
    final pins = ApiConfig.pinnedSha256;
    if (pins.isEmpty) return;

    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () =>
          HttpClient(context: SecurityContext(withTrustedRoots: true)),
      validateCertificate: (certificate, host, port) {
        if (certificate == null || host != expectedHost) return false;
        final fingerprint = sha256.convert(certificate.der).toString();
        return pins.contains(fingerprint);
      },
    );
  }
}
