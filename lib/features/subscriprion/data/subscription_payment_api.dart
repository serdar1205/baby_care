import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/features/subscriprion/data/models/plan_dto.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_url_parser.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_checkout_session.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_gateway.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_status.dart';
import 'package:dio/dio.dart';

class SubscriptionPaymentApi {
  SubscriptionPaymentApi(this._client);

  final DioClient _client;

  Future<ApiResult<SubscriptionCheckoutSession>> initiateCardPayment({
    required int planId,
    required SubscriptionPaymentGateway gateway,
  }) async {
    try {
      final response = await _client.dio.post<dynamic>(
        ApiEndpoints.subscriptionPaymentInitiate,
        data: buildInitiateCardPaymentPayload(planId: planId, gateway: gateway),
      );

      final session = SubscriptionPaymentUrlParser.parseSession(response.data);
      if (session == null) {
        return ApiResult.failure(
          ApiError(
            message: 'Empty checkout response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      if (!session.checkoutUri.hasScheme ||
          (session.checkoutUri.scheme != 'http' &&
              session.checkoutUri.scheme != 'https')) {
        return ApiResult.failure(
          ApiError(message: 'Invalid checkout URL', type: ApiErrorType.unknown),
        );
      }

      return ApiResult.success(session);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<SubscriptionPaymentStatusResult>> checkPaymentStatus({
    required int paymentId,
  }) async {
    try {
      final response = await _client.dio.get<dynamic>(
        ApiEndpoints.paymentStatus(paymentId),
      );
      final parsed = parsePaymentStatusBody(response.data);
      if (parsed == null) {
        return ApiResult.failure(
          const ApiError(
            message: 'Unexpected payment status response',
            type: ApiErrorType.unknown,
          ),
        );
      }
      return ApiResult.success(parsed);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<String>> redeemPromoCode({required String code}) async {
    try {
      final response = await _client.dio.post<dynamic>(
        ApiEndpoints.promoCodeRedeem,
        data: {'code': code},
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          const ApiError(
            message: 'Unexpected promo code response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      final isSuccess = data['success'] == true;
      if (!isSuccess) {
        return ApiResult.failure(
          ApiError(
            message: data['message']?.toString() ?? 'Promo code redeem failed',
            type: ApiErrorType.validation,
          ),
        );
      }
      return ApiResult.success(readApiSuccessMessage(data) ?? '');
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<List<PlanDto>>> fetchSubscriptionPlans() async {
    try {
      final response = await _client.dio.get<dynamic>(
        ApiEndpoints.subscriptionPlans,
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return ApiResult.failure(
          const ApiError(
            message: 'Unexpected subscription plans response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      final rawList = data['data'];
      if (rawList is! List) {
        return ApiResult.failure(
          const ApiError(
            message: 'Missing plans list',
            type: ApiErrorType.unknown,
          ),
        );
      }

      final plans = rawList
          .whereType<Map<String, dynamic>>()
          .map(PlanDto.fromJson)
          .toList(growable: false);
      return ApiResult.success(plans);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        const ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}

Map<String, dynamic> buildInitiateCardPaymentPayload({
  required int planId,
  required SubscriptionPaymentGateway gateway,
}) {
  return {'plan_id': planId, 'gateway': gateway.apiValue};
}

/// Reads `status` and `message` from a payment status or payment/complete body.
///
/// `message` is the admin text returned on a successful payment. It may sit on
/// the root object or inside `data`.
SubscriptionPaymentStatusResult? parsePaymentStatusBody(Object? body) {
  final data = _asStringKeyMap(body);
  if (data == null) return null;

  final payload = _statusPayload(data);
  final status = SubscriptionPaymentStatusX.fromApiValue(
    payload['status']?.toString(),
  );
  if (status == null) return null;

  return SubscriptionPaymentStatusResult(
    status: status,
    message: readApiSuccessMessage(payload) ?? readApiSuccessMessage(data),
  );
}

/// Non-empty `message` from a success payload, including a nested `data` map.
String? readApiSuccessMessage(Map<String, dynamic> data) {
  final direct = _nonEmptyMessage(data['message']);
  if (direct != null) return direct;

  final nested = _asStringKeyMap(data['data']);
  if (nested == null) return null;
  return _nonEmptyMessage(nested['message']);
}

Map<String, dynamic> _statusPayload(Map<String, dynamic> data) {
  if (SubscriptionPaymentStatusX.fromApiValue(data['status']?.toString()) !=
      null) {
    return data;
  }
  final nested = _asStringKeyMap(data['data']);
  if (nested != null &&
      SubscriptionPaymentStatusX.fromApiValue(nested['status']?.toString()) !=
          null) {
    return nested;
  }
  return data;
}

Map<String, dynamic>? _asStringKeyMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, item) => MapEntry(key.toString(), item));
  }
  return null;
}

String? _nonEmptyMessage(Object? value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty) return null;
  return text;
}
