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

  group('MediaFilesMeta.banners', () {
    test('parses meta.banners when present', () {
      final meta = MediaFilesMeta.fromJson({
        'current_page': 1,
        'last_page': 3,
        'per_page': 15,
        'total': 40,
        'banners': [
          {
            'id': 7,
            'media_id': 2,
            'image': 'https://host/storage/media-banners/abc123.webp',
            'sort_order': 1,
            'status': true,
          },
          {
            'id': 8,
            'media_id': 2,
            'image': 'https://host/storage/media-banners/def456.webp',
            'sort_order': 0,
            'status': true,
          },
        ],
      });

      expect(meta.banners, hasLength(2));
      expect(meta.banners.map((b) => b.id), [8, 7]);
      expect(
        meta.banners.first.image,
        'https://host/storage/media-banners/def456.webp',
      );
      expect(meta.hasMore, isTrue);
    });

    test('returns empty banners when meta.banners is missing', () {
      final meta = MediaFilesMeta.fromJson({
        'current_page': 1,
        'last_page': 1,
        'per_page': 15,
        'total': 0,
      });

      expect(meta.banners, isEmpty);
      expect(meta.hasMore, isFalse);
    });

    test('copyWith can keep banners from page 1', () {
      final page1 = MediaFilesMeta.fromJson({
        'current_page': 1,
        'last_page': 2,
        'per_page': 15,
        'total': 20,
        'banners': [
          {'id': 1, 'image': 'https://host/a.webp', 'sort_order': 0},
        ],
      });
      final page2 = MediaFilesMeta.fromJson({
        'current_page': 2,
        'last_page': 2,
        'per_page': 15,
        'total': 20,
        'banners': [
          {'id': 1, 'image': 'https://host/a.webp', 'sort_order': 0},
        ],
      });
      final merged = page2.copyWith(banners: page1.banners);

      expect(identical(merged.banners, page1.banners), isTrue);
      expect(merged.currentPage, 2);
    });
  });
}

const Object _missing = Object();
