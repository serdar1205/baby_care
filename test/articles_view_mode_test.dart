import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArticlesViewMode.fromName', () {
    test('parses known values', () {
      expect(ArticlesViewMode.fromName('list'), ArticlesViewMode.list);
      expect(ArticlesViewMode.fromName('grid'), ArticlesViewMode.grid);
    });

    test('falls back to list for unknown or empty values', () {
      expect(ArticlesViewMode.fromName(null), ArticlesViewMode.list);
      expect(ArticlesViewMode.fromName(''), ArticlesViewMode.list);
      expect(ArticlesViewMode.fromName('unknown'), ArticlesViewMode.list);
    });
  });

  group('ArticleCategoryModel.coverImage', () {
    test('prefers first images entry when present', () {
      final model = ArticleCategoryModel(
        id: 1,
        title: 'Title',
        image: 'fallback.jpg',
        order: 0,
        images: const [ArticleImageItem(id: 1, image: 'first.jpg')],
      );

      expect(model.coverImage, 'first.jpg');
    });

    test('uses image when images list is empty', () {
      final model = ArticleCategoryModel(
        id: 1,
        title: 'Title',
        image: 'fallback.jpg',
        order: 0,
      );

      expect(model.coverImage, 'fallback.jpg');
    });
  });
}
