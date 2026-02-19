
import 'package:baby_care/core/result/api_result.dart';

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
  void logout(LoginRequest request) {

  }
}

