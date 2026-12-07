import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:baby_care/features/profile/data/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository repository;

  ProfileCubit(this.repository) : super(const ProfileInitial());

  Future<void> load() async {
    emit(const ProfileLoading());

    final result = await repository.getProfile();

    if (result.isSuccess && result.data != null) {
      emit(ProfileLoaded(result.data!, isUpdating: false));
    } else {
      emit(ProfileError(result.error?.type));
    }
  }

  Future<void> refresh() async {
    await load();
  }

  Future<void> completeRegistration(UserModel user) async {
    emit(const ProfileLoading());
    final result = await repository.updateProfile(user);
    if (result.isSuccess) {
      emit(ProfileLoaded(result.data ?? user));
    } else {
      emit(ProfileError(result.error?.type));
    }
  }

  Future<void> updateProfile(UserModel user) async {
    final current = state;
    if (current is! ProfileLoaded) return;

    emit(ProfileLoaded(current.user, isUpdating: true));

    final result = await repository.updateProfile(user);

    if (result.isSuccess) {
      final updatedUser = result.data;
      if (updatedUser != null) {
        emit(ProfileLoaded(updatedUser, isUpdating: false));
      } else {
        await load();
      }
    } else {
      emit(ProfileError(result.error?.type));
    }
  }
}
