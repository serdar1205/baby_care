import 'package:flutter/foundation.dart';

enum VideoPlaybackLoopMode { off, one, all }

@immutable
class VideoPlaybackPrefs {
  const VideoPlaybackPrefs({
    this.shuffleEnabled = false,
    this.loopMode = VideoPlaybackLoopMode.off,
  });

  final bool shuffleEnabled;
  final VideoPlaybackLoopMode loopMode;

  VideoPlaybackPrefs copyWith({
    bool? shuffleEnabled,
    VideoPlaybackLoopMode? loopMode,
  }) {
    return VideoPlaybackPrefs(
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      loopMode: loopMode ?? this.loopMode,
    );
  }
}

/// Session-wide loop/shuffle so switching videos keeps the same controls.
class VideoPlaybackPrefsStore {
  VideoPlaybackPrefsStore._();

  static final ValueNotifier<VideoPlaybackPrefs> notifier =
      ValueNotifier(const VideoPlaybackPrefs());

  static VideoPlaybackPrefs get current => notifier.value;

  static void set(VideoPlaybackPrefs prefs) {
    if (notifier.value.shuffleEnabled == prefs.shuffleEnabled &&
        notifier.value.loopMode == prefs.loopMode) {
      return;
    }
    notifier.value = prefs;
  }
}
