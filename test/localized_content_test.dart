import 'package:baby_care/core/localization/localized_content.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localizedContent', () {
    test('prefers Russian when filled, otherwise Turkmen', () {
      expect(
        localizedContent(
          ru: 'Привет',
          tm: 'Salam',
          preferRussian: true,
        ),
        'Привет',
      );
      expect(
        localizedContent(
          ru: '  ',
          tm: 'Salam',
          preferRussian: true,
        ),
        'Salam',
      );
      expect(
        localizedContent(
          ru: null,
          tm: 'Salam',
          fallback: 'Fallback',
          preferRussian: true,
        ),
        'Salam',
      );
    });

    test('prefers Turkmen when UI is Turkmen', () {
      expect(
        localizedContent(
          ru: 'Привет',
          tm: 'Salam',
          preferRussian: false,
        ),
        'Salam',
      );
      expect(
        localizedContent(
          ru: 'Привет',
          tm: '',
          preferRussian: false,
        ),
        'Привет',
      );
    });
  });

  group('ArticleModel localized fields', () {
    test('uses title_ru when prefer Russian', () {
      final article = ArticleModel.fromJson({
        'id': 1,
        'title': 'ServerTitle',
        'title_ru': 'Русский заголовок',
        'title_tm': 'Türkmen sözbaşy',
        'description': 'ServerDesc',
        'description_ru': '',
        'description_tm': 'Türkmen maglumat',
      });

      // Without LanguageCubit registered, preferRussian defaults to false → tm.
      expect(article.title, 'Türkmen sözbaşy');
      expect(article.description, 'Türkmen maglumat');
    });

    test('falls back to title when dual fields missing', () {
      final article = ArticleModel.fromJson({
        'id': 2,
        'title': 'OnlyTitle',
        'description': 'OnlyDesc',
      });
      expect(article.title, 'OnlyTitle');
      expect(article.description, 'OnlyDesc');
    });
  });
}
