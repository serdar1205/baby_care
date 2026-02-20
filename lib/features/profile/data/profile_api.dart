
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/result/dio_error_mapper.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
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

}
