import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:dio/dio.dart';

class ProfileApi {
  final DioClient client;

  ProfileApi(this.client);

  Future<ApiResult<UserModel>> getProfile() async {
    try {
      final response = await client.dio.get(ApiEndpoints.profile);

      final model = UserModel.fromJson(response.data['data']);
      return ApiResult.success(model);
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }

  Future<ApiResult<UserModel>> updateProfile(Map<String, dynamic> body) async {
    try {
      final response = await client.dio.patch(ApiEndpoints.profile, data: body);

      final data = response.data;
      if (data != null &&
          data is Map<String, dynamic> &&
          data['data'] != null) {
        final model = UserModel.fromJson(data['data'] as Map<String, dynamic>);
        return ApiResult.success(model);
      }
      return ApiResult.success();
    } on DioException catch (e) {
      return ApiResult.failure(DioErrorMapper.map(e));
    } catch (e) {
      return ApiResult.failure(
        ApiError(message: 'Unknown error', type: ApiErrorType.unknown),
      );
    }
  }
}
