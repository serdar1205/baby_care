import 'package:baby_care/features/profile/data/models/user_dto.dart';
import 'package:baby_care/features/profile/data/profile_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'profile_state.dart';


class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepository repository;

  ProfileCubit(this.repository) : super(const ProfileInitial());

  Future<void> load() async {
    emit(const ProfileLoading());

    final result = await repository.getProfile();

    if (result.isSuccess && result.data != null) {
      emit(ProfileLoaded(result.data!));
    } else {
      emit(
        ProfileError(
          result.error?.message ?? 'Failed to load profile',
        ),
      );
    }
  }

  Future<void> refresh() async {
    await load();
  }
}

