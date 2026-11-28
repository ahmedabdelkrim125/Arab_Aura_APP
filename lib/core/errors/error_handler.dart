import 'dart:io';

import 'package:dio/dio.dart';

import '../network/api_config.dart';
import 'failure.dart';

class ErrorHandler {
  ErrorHandler._();

  static Failure fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const Failure(type: FailureType.timeout);

      case DioExceptionType.connectionError:
        return const Failure(type: FailureType.noInternet);

      case DioExceptionType.badCertificate:
        return const Failure(type: FailureType.badCertificate);

      case DioExceptionType.cancel:
        return const Failure(type: FailureType.cancelled);

      case DioExceptionType.badResponse:
        return _fromResponse(error.response);

      case DioExceptionType.unknown:
        final inner = error.error;

        if (inner is SocketException) {
          return const Failure(type: FailureType.noInternet);
        }

        if (inner is HandshakeException || inner is TlsException) {
          return const Failure(type: FailureType.badCertificate);
        }

        if (inner is FormatException) {
          return const Failure(type: FailureType.parsing);
        }

        return const Failure(type: FailureType.unknown);
    }
  }

  static Failure fromObject(Object error) {
    if (error is FormatException || error is TypeError) {
      return const Failure(type: FailureType.parsing);
    }

    return const Failure(type: FailureType.unknown);
  }

  static Failure _fromResponse(Response<dynamic>? response) {
    final status = response?.statusCode;
    final message = _extractMessage(response?.data);

    final type = _typeFromStatus(status);

    return Failure(type: type, serverMessage: message, statusCode: status);
  }

  static FailureType _typeFromStatus(int? status) {
    if (status == null) return FailureType.unknown;
    if (status == 400 || status == 422) return FailureType.badRequest;
    if (status == 401) return FailureType.unauthorized;
    if (status == 403) return FailureType.forbidden;
    if (status == 404) return FailureType.notFound;
    if (status == 409) return FailureType.conflict;
    if (status == 429) return FailureType.tooManyRequests;
    if (status >= 500) return FailureType.server;

    return FailureType.unknown;
  }

  static String? _extractMessage(dynamic data) {
    if (data is! Map) return null;

    final message = data['message'];

    if (message is! String) return null;

    final trimmed = message.trim();

    if (trimmed.isEmpty || trimmed.length > ApiConfig.maxServerMessageLength) {
      return null;
    }

    return trimmed;
  }
}
