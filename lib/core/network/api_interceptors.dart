import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Interceptor hook for attaching auth headers and logging in debug builds.
class ApiInterceptors extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Future Sprint: attach Bearer JWT from secure token storage when auth lands.
    if (kDebugMode) {
      debugPrint('[API] -> ${options.method} ${options.uri}');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API] <- ${response.statusCode} ${response.requestOptions.uri}',
      );
    }
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[API] !! ${err.response?.statusCode ?? err.type} ${err.requestOptions.uri}',
      );
    }
    super.onError(err, handler);
  }
}
