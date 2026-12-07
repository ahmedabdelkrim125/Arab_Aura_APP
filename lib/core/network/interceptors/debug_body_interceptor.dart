import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Debug-only: prints `STATUS METHOD path` plus a truncated, redacted response
/// body so API shape problems can be diagnosed from the console / pasted logs.
///
/// Request bodies are never printed (they contain passwords). Secrets in
/// responses (tokens, passwords, OTP codes) are replaced with `***`.
class DebugBodyInterceptor extends Interceptor {
  static const int _maxChars = 1800;
  static const Set<String> _secretKeys = {
    'token',
    'accesstoken',
    'refreshtoken',
    'password',
    'otpcode',
    'otp',
    'devicetoken',
  };

  /// For `/auth/login` prints what is actually sent (never the password
  /// itself): the keys, the email, the password length and any character that
  /// is not plain printable ASCII, e.g. `U+200F@0` = an invisible RTL mark at
  /// position 0. That is what exposes "looks right but is rejected" logins.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final data = options.data;
    if (options.path.endsWith('/auth/login') && data is Map) {
      final email = '${data['email'] ?? ''}';
      final password = '${data['password'] ?? ''}';
      debugPrint(
        '[API] login payload keys=${data.keys.toList()} '
        'email="$email" emailLen=${email.length} '
        'passwordLen=${password.length} '
        'oddChars(email)=${_odd(email)} oddChars(password)=${_odd(password)}',
      );
    }
    handler.next(options);
  }

  static List<String> _odd(String s) {
    final out = <String>[];
    for (var i = 0; i < s.runes.length; i++) {
      final r = s.runes.elementAt(i);
      if (r < 0x21 || r > 0x7E) {
        out.add('U+${r.toRadixString(16).toUpperCase().padLeft(4, '0')}@$i');
      }
    }
    return out;
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(
      '${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri.path}',
      response.data,
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log(
      '${err.response?.statusCode ?? err.type.name} '
      '${err.requestOptions.method} ${err.requestOptions.uri.path}',
      err.response?.data,
    );
    handler.next(err);
  }

  void _log(String head, dynamic data) {
    var body = '';
    try {
      body = jsonEncode(_redact(data));
    } catch (_) {
      body = data.toString();
    }
    if (body.length > _maxChars) body = '${body.substring(0, _maxChars)}…';
    debugPrint('[API] $head\n[API]   $body');
  }

  dynamic _redact(dynamic v) {
    if (v is Map) {
      return {
        for (final e in v.entries)
          e.key: _secretKeys.contains(e.key.toString().toLowerCase())
              ? '***'
              : _redact(e.value),
      };
    }
    if (v is List) return v.map(_redact).toList();
    return v;
  }
}
