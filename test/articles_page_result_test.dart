import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/data/models/articles_page_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ArticlesPageResult.fromJson', () {
    test('parses articles, is_liked 0/1, and meta.banners', () {
      final page = ArticlesPageResult.fromJson({
        'success': true,
        'data': [
          {'id': 1, 'title': 'Feeding', 'is_liked': 1, 'image': 'http://a'},
          {'id': 2, 'title': 'Sleep', 'is_liked': 0},
          {'id': 3, 'title': 'Play', 'is_liked': true},
        ],
        'meta': {
          'description': 'Category intro',
          'banners': [
            {'id': 8, 'image': 'http://slide', 'sort_order': 0},
          ],
        },
      });

      expect(page.articles, hasLength(3));
      expect(page.articles[0].isLiked, isTrue);
      expect(page.articles[1].isLiked, isFalse);
      expect(page.articles[2].isLiked, isTrue);
      expect(page.banners, hasLength(1));
      expect(page.banners.first.image, 'http://slide');
      expect(page.description, 'Category intro');
    });
  });

  test('ArticleModel.parseIsLiked accepts bool, int, and string', () {
    expect(ArticleModel.parseIsLiked(true), isTrue);
    expect(ArticleModel.parseIsLiked(false), isFalse);
    expect(ArticleModel.parseIsLiked(1), isTrue);
    expect(ArticleModel.parseIsLiked(0), isFalse);
    expect(ArticleModel.parseIsLiked('1'), isTrue);
    expect(ArticleModel.parseIsLiked('true'), isTrue);
    expect(ArticleModel.parseIsLiked(null), isFalse);
  });
}
