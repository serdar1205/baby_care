import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/storage/secure_storage.dart';

import 'auth_datasource.dart';
import 'models/register_request.dart';

class AuthRepository {
  final AuthRemoteDataSource remote;

  AuthRepository(this.remote);

  Future<ApiResult<void>> register(RegisterRequest request) {
    return remote.register(request);
  }

  Future<ApiResult<void>> login(LoginRequest request) {
    return remote.login(request);
  }

  Future<ApiResult<bool>> logout() async {
    try {
      await locator<SecureStorage>().clearTokens();
      return ApiResult.success(true);
    } catch (e) {
      return ApiResult.success(false);
    }
  }
}
