import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/features/profile/data/profile_api.dart';

import 'models/user_dto.dart';

class ProfileRepository {
  final ProfileApi remote;

  ProfileRepository(this.remote);

  Future<ApiResult<UserModel>>  getProfile() {
    return remote.getProfile();
  }

}
