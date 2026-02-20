import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'media_state.dart';

class MediaCubit extends Cubit<MediaState> {
  MediaCubit() : super(MediaInitial());
}
