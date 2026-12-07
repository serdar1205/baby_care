import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/banner_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BannerLink', () {
    test('parses babejigim article deeplink', () {
      expect(BannerLink.parseArticleId('babejigim://article/55'), 55);
      expect(BannerLink.parseArticleId('https://example.com'), isNull);
    });

    test('resolves article tap from article_id', () {
      const banner = AdBannerModel(
        id: 10,
        image: 'http://img',
        linkType: 'article',
        articleId: 55,
        deeplink: 'babejigim://article/55',
      );

      final action = BannerLink.resolve(banner);
      expect(action.target, BannerLinkTarget.article);
      expect(action.articleId, 55);
    });

    test('resolves article tap from deeplink when article_id is missing', () {
      const banner = AdBannerModel(
        id: 10,
        image: 'http://img',
        linkType: 'article',
        deeplink: 'babejigim://article/77',
      );

      final action = BannerLink.resolve(banner);
      expect(action.target, BannerLinkTarget.article);
      expect(action.articleId, 77);
    });

    test('resolves external url tap', () {
      const banner = AdBannerModel(
        id: 11,
        image: 'http://img',
        linkType: 'url',
        link: 'https://example.com/offer',
      );

      final action = BannerLink.resolve(banner);
      expect(action.target, BannerLinkTarget.url);
      expect(action.url, 'https://example.com/offer');
    });
  });
}
