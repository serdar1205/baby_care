import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArticleModel images', () {
    test('uses first gallery image when image is null', () {
      final model = ArticleModel.fromJson({
        'id': 485,
        'title': 'Nilrich Vitamin C',
        'image': null,
        'images': [
          {
            'id': 1207,
            'image':
                'https://babejigiminidegi.com.tm/storage/articles/first.webp',
          },
          {
            'id': 1208,
            'image':
                'https://babejigiminidegi.com.tm/storage/articles/second.webp',
          },
        ],
      });

      expect(
        model.coverImage,
        'https://babejigiminidegi.com.tm/storage/articles/first.webp',
      );
      expect(model.displayImageUrls, [
        'https://babejigiminidegi.com.tm/storage/articles/first.webp',
        'https://babejigiminidegi.com.tm/storage/articles/second.webp',
      ]);
    });

    test('keeps image when it is set', () {
      final model = ArticleModel.fromJson({
        'id': 1,
        'image': 'cover.jpg',
        'images': [
          {'id': 2, 'image': 'gallery.jpg'},
        ],
      });

      expect(model.coverImage, 'cover.jpg');
      expect(model.displayImageUrls, ['gallery.jpg']);
    });
  });
}
