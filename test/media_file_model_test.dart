import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const streamUrl =
      'https://babejigiminidegi.com.tm/api/stream/media-files/clip.mp4';
  const hlsUrl =
      'https://babejigiminidegi.com.tm/storage/media-files/hls/clip/master.m3u8';

  Map<String, dynamic> mediaJson({Object? hlsUrl = _missing}) {
    return {
      'id': 42,
      'title': 'Clip',
      'image': 'https://example.com/cover.jpg',
      'stream_url': streamUrl,
      'category_media_id': 1,
      if (!identical(hlsUrl, _missing)) 'hls_url': hlsUrl,
    };
  }

  group('MediaFileModel.hlsUrl', () {
    test('uses hls_url as playbackUrl when present', () {
      final media = MediaFileModel.fromJson(mediaJson(hlsUrl: hlsUrl));

      expect(media.hlsUrl, hlsUrl);
      expect(media.playbackUrl, hlsUrl);
      expect(media.streamUrl, streamUrl);
    });

    test('falls back to stream_url when hls_url is null', () {
      final media = MediaFileModel.fromJson(mediaJson(hlsUrl: null));

      expect(media.hlsUrl, isNull);
      expect(media.playbackUrl, streamUrl);
    });

    test('treats empty hls_url as null', () {
      final media = MediaFileModel.fromJson(mediaJson(hlsUrl: '   '));

      expect(media.hlsUrl, isNull);
      expect(media.playbackUrl, streamUrl);
    });

    test('treats missing hls_url as null', () {
      final media = MediaFileModel.fromJson(mediaJson());

      expect(media.hlsUrl, isNull);
      expect(media.playbackUrl, streamUrl);
    });

    test('copyWith keeps hlsUrl', () {
      final media = MediaFileModel.fromJson(mediaJson(hlsUrl: hlsUrl));
      final copied = media.copyWith(likeCount: 9, isLiked: true);

      expect(copied.hlsUrl, hlsUrl);
      expect(copied.playbackUrl, hlsUrl);
      expect(copied.streamUrl, streamUrl);
      expect(copied.likeCount, 9);
      expect(copied.isLiked, isTrue);
    });
  });
}

const Object _missing = Object();
