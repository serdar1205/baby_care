import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'media_files_state.dart';

class MediaFilesCubit extends Cubit<MediaFilesState> {
  MediaFilesCubit(this._repository) : super(const MediaFilesState());

  final MediaRepository _repository;

  Future<void> load(int categoryMediaId, {int page = 1}) async {
    if (page == 1) {
      emit(
        state.copyWith(
          status: MediaFilesStatus.loading,
          items: const [],
          banners: const [],
          meta: null,
          errorMessage: null,
          isLoadingMore: false,
        ),
      );
    } else {
      if (state.isLoadingMore || !(state.meta?.hasMore ?? false)) return;
      emit(state.copyWith(isLoadingMore: true));
    }

    final result = await _repository.getMediaFiles(
      categoryMediaId,
      page: page,
      perPage: 15,
    );

    if (result.isSuccess) {
      final response = result.data!;
      final newItems = page == 1
          ? response.data
          : [...state.items, ...response.data];
      // Banners come with every page when category_media_id is set; keep page 1.
      final banners = page == 1 ? response.banners : state.banners;
      emit(
        state.copyWith(
          status: MediaFilesStatus.success,
          items: newItems,
          banners: banners,
          meta: response.meta.copyWith(banners: banners),
          isLoadingMore: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: page == 1 ? MediaFilesStatus.failure : MediaFilesStatus.success,
        errorMessage: result.error?.message ?? 'Failed to load media files',
        isLoadingMore: false,
      ),
    );
  }
}
