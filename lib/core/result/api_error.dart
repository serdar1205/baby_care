class ApiError {
  final String message;
  final int? statusCode;
  final ApiErrorType type;

  const ApiError({required this.message, required this.type, this.statusCode});

  @override
  String toString() {
    return 'ApiError(type: $type, code: $statusCode, message: $message)';
  }
}

enum ApiErrorType {
  network,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  server,
  validation,
  unknown,
}
