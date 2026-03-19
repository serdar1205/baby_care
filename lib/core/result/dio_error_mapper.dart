import 'package:dio/dio.dart';
import 'api_error.dart';

class DioErrorMapper {
  static ApiError map(DioException e) {
    // Таймаут
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      return const ApiError(
        message: 'Connection timeout',
        type: ApiErrorType.timeout,
      );
    }

    // Нет интернета
    if (e.type == DioExceptionType.connectionError) {
      return const ApiError(
        message: 'No internet connection',
        type: ApiErrorType.network,
      );
    }

    final status = e.response?.statusCode;

    switch (status) {
      case 400:
        return ApiError(
          message: _extractMessage(e) ?? 'Validation error',
          type: ApiErrorType.validation,
          statusCode: status,
        );
      case 401:
        return const ApiError(
          message: 'Unauthorized',
          type: ApiErrorType.unauthorized,
          statusCode: 401,
        );
      case 403:
        return const ApiError(
          message: 'Forbidden',
          type: ApiErrorType.forbidden,
          statusCode: 403,
        );
      case 404:
        return const ApiError(
          message: 'Not found',
          type: ApiErrorType.notFound,
          statusCode: 404,
        );
      case 500:
      case 502:
      case 503:
        return const ApiError(
          message: 'Server error',
          type: ApiErrorType.server,
        );
      default:
        return ApiError(
          message: _extractMessage(e) ?? 'Unknown error',
          type: ApiErrorType.unknown,
          statusCode: status,
        );
    }
  }

  static String? _extractMessage(DioException e) {
    final data = e.response?.data;

    if (data is Map<String, dynamic>) {
      // Prefer first field error (e.g. errors.phone[0]) over top-level message
      final errors = data['errors'];
      if (errors is Map<String, dynamic>) {
        for (final fieldMessages in errors.values) {
          if (fieldMessages is List && fieldMessages.isNotEmpty) {
            final first = fieldMessages.first;
            if (first != null) return first.toString();
          }
        }
      }
      return data['message']?.toString();
    }

    return null;
  }
}
