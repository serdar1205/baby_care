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
      case 422:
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
    final raw = e.response?.data;
    final Map<String, dynamic>? data = _asStringKeyedMap(raw);
    if (data == null) return null;

    // Prefer first field error (e.g. errors.phone[0]) over top-level message
    final errors = data['errors'];
    if (errors is Map<String, dynamic>) {
      for (final fieldMessages in errors.values) {
        if (fieldMessages is List && fieldMessages.isNotEmpty) {
          final first = fieldMessages.first;
          if (first != null) {
            final s = first.toString().trim();
            if (s.isNotEmpty) return s;
          }
        }
        if (fieldMessages is String) {
          final s = fieldMessages.trim();
          if (s.isNotEmpty) return s;
        }
      }
    }

    final top = data['message']?.toString().trim();
    if (top != null && top.isNotEmpty) return top;

    return null;
  }

  /// Normalizes JSON object or JSON string body to a flat map.
  static Map<String, dynamic>? _asStringKeyedMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((k, v) => MapEntry(k.toString(), v));
    }
    return null;
  }
}
