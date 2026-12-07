import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/storage/secure_storage.dart';

import 'auth_datasource.dart';
import 'models/otp_models.dart';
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

  Future<ApiResult<OtpRequestResult>> requestOtp(String phone) {
    return remote.requestOtp(phone);
  }

  Future<ApiResult<VerifyOtpResult>> verifyOtp({
    required String phone,
    required String code,
  }) {
    return remote.verifyOtp(phone: phone, code: code);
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
