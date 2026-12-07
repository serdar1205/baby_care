import 'package:baby_care/features/banner/data/banner_model.dart';
import 'package:baby_care/features/banner/data/banner_repo.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'banner_state.dart';

class BannerCubit extends Cubit<BannerState> {
  final BannerRepository repository;

  BannerCubit(this.repository) : super(const BannerState());

  Future<void> load(String type) async {
    emit(
      state.copyWithType(
        type,
        state.slice(type).copyWith(status: LoadStatus.loading, error: null),
      ),
    );

    final result = await repository.getBanners(type);

    if (result.isSuccess) {
      emit(
        state.copyWithType(
          type,
          BannerSlice(
            status: LoadStatus.success,
            items: result.data ?? const [],
          ),
        ),
      );
      return;
    }

    final err = result.error;
    emit(
      state.copyWithType(
        type,
        BannerSlice(
          status: LoadStatus.failure,
          items: const [],
          error: err?.message ?? 'Error',
        ),
      ),
    );
  }

  Future<void> loadAll(List<String> types) async {
    await Future.wait(types.map(load));
  }
}
