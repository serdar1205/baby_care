import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/features/subscriprion/data/models/plan_dto.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_url_parser.dart';
import 'package:dio/dio.dart';

class SubscriptionPaymentApi {
  SubscriptionPaymentApi(this._client);

  final DioClient _client;

  Future<ApiResult<Uri>> initiateCardPayment({required int planId}) async {
    try {
      final response = await _client.dio.post<dynamic>(
        ApiEndpoints.subscriptionPaymentInitiate,
        data: {'plan_id': planId},
      );

      final uri = SubscriptionPaymentUrlParser.parse(response.data);
      if (uri == null) {
        return ApiResult.failure(
          ApiError(
            message: 'Empty checkout response',
            type: ApiErrorType.unknown,
          ),
        );
      }

      if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return ApiResult.failure(
          ApiError(message: 'Invalid checkout URL', type: ApiErrorType.unknown),
        );
      }

      return ApiResult.success(uri);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (_) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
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
