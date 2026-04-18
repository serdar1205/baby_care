import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/l10n/app_localizations.dart';

/// Maps [ApiErrorType] to a localized error message.
/// Use this instead of comparing state.message to hardcoded English strings.
extension ErrorMessageHelper on AppLocalizations {
  /// Returns the localized string for the given error type.
  /// When [type] is null, returns [error_message].
  String errorForType(ApiErrorType? type) {
    if (type == null) return error_message;
    switch (type) {
      case ApiErrorType.network:
        return error_connection;
      case ApiErrorType.timeout:
        return error_connection;
      case ApiErrorType.unauthorized:
        return error_auth;
      case ApiErrorType.forbidden:
        return error_forbidden;
      case ApiErrorType.notFound:
        return error_not_found;
      case ApiErrorType.server:
        return error_server;
      case ApiErrorType.validation:
        return error_validation;
      case ApiErrorType.unknown:
        return error_message;
    }
  }

  /// Snackbar text for auth failures: localized by [errorType], with optional
  /// [detailMessage] for validation errors or unknown fallbacks.
  String authFailureMessage({
    ApiErrorType? errorType,
    String detailMessage = '',
  }) {
    if (errorType == ApiErrorType.validation && detailMessage.isNotEmpty) {
      return detailMessage;
    }
    if (errorType != null) {
      return errorForType(errorType);
    }
    if (detailMessage.isNotEmpty) {
      return detailMessage;
    }
    return error_message;
  }
}
