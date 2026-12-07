import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'media_state.dart';

class MediaCubit extends Cubit<MediaState> {
  MediaCubit(this._repository) : super(const MediaState());

  final MediaRepository _repository;

  static const String videoType = 'video';
  static const String audioType = 'audio';

  Future<void> loadVideoCategories() async {
    emit(state.copyWith(status: MediaStatus.loading, errorMessage: null));

    final result = await _repository.getMediaCategories(videoType);

    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: MediaStatus.success,
          categories: result.data ?? [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MediaStatus.failure,
        categories: const [],
        errorMessage:
            result.error?.message ?? 'Failed to load video categories',
      ),
    );
  }

  Future<void> loadAudioCategories() async {
    emit(state.copyWith(status: MediaStatus.loading, errorMessage: null));

    final result = await _repository.getMediaCategories(audioType);

    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: MediaStatus.success,
          categories: result.data ?? [],
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MediaStatus.failure,
        categories: const [],
        errorMessage:
            result.error?.message ?? 'Failed to load audio categories',
      ),
    );
  }
}
