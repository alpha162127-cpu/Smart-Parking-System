import 'package:dio/dio.dart';
import 'app_exception.dart';

/// Maps raw framework/network errors into user-safe [AppException] instances.
class ErrorHandler {
  const ErrorHandler._();

  static AppException handle(Object error) {
    if (error is AppException) {
      return error;
    }
    if (error is DioException) {
      return fromDioException(error);
    }
    return const UnknownException();
  }

  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        final serverMessage =
            data is Map<String, dynamic> ? data['message']?.toString() : null;
        final errorCode =
            data is Map<String, dynamic> ? data['errorCode']?.toString() : null;

        if (statusCode == 401 || statusCode == 403) {
          return UnauthorizedException(
            message: serverMessage ?? 'Access denied. Please sign in again.',
            statusCode: statusCode,
          );
        }
        if (statusCode != null && statusCode >= 400 && statusCode < 500) {
          return ValidationException(
            message: serverMessage ?? 'Invalid request.',
            code: errorCode ?? 'CLIENT_ERROR',
            statusCode: statusCode,
          );
        }
        return ServerException(
          message: serverMessage ??
              'Server error occurred. Please try again later.',
          code: errorCode ?? 'SERVER_ERROR',
          statusCode: statusCode,
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownException();
    }
  }
}
