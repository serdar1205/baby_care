import 'package:baby_care/features/articles/data/models/category_dto.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_feed_list.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';
import 'package:baby_care/features/media/presentation/widgets/media_category_feed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryFeedResponse.fromJson', () {
    test('parses mixed category and banner items and skips unknown types', () {
      final feed = CategoryFeedResponse.fromJson({
        'success': true,
        'data': [
          {
            'item_type': 'category',
            'id': 1,
            'title': 'Newborn',
            'image': 'http://img/1',
            'order': 0,
          },
          {
            'item_type': 'banner',
            'id': 10,
            'image': 'http://img/banner',
            'link_type': 'article',
            'link': 'babejigim://article/55',
            'article_id': 55,
            'deeplink': 'babejigim://article/55',
            'sort_order': 0,
          },
          {'item_type': 'unknown', 'id': 99},
          {
            'item_type': 'category',
            'id': 2,
            'title': 'Sleep',
            'image': 'http://img/2',
          },
        ],
        'meta': {
          'banners': [
            {'id': 1, 'image': 'http://img/slide', 'sort_order': 2},
            {'id': 2, 'image': 'http://img/slide2', 'sort_order': 1},
          ],
        },
      });

      expect(feed.items, hasLength(3));
      expect(feed.items[0], isA<CategoryFeedCategory>());
      expect((feed.items[0] as CategoryFeedCategory).category.title, 'Newborn');
      expect(feed.items[1], isA<CategoryFeedBanner>());
      final banner = (feed.items[1] as CategoryFeedBanner).banner;
      expect(banner.articleId, 55);
      expect(banner.linkType, 'article');
      expect(feed.categories, hasLength(2));
      expect(feed.banners.map((item) => item.id), [2, 1]);
      expect(feed.description, isEmpty);
    });

    test('parses meta.description for the parent category', () {
      final feed = CategoryFeedResponse.fromJson({
        'data': [
          {'item_type': 'category', 'id': 1, 'title': 'Sleep'},
        ],
        'meta': {
          'description': '  How babies sleep  ',
          'banners': [
            {'id': 4, 'image': 'http://img/slide', 'sort_order': 0},
          ],
        },
      });

      expect(feed.description, 'How babies sleep');
      expect(feed.banners.single.image, 'http://img/slide');
    });

    test('treats missing item_type as category', () {
      final feed = CategoryFeedResponse.fromJson({
        'data': [
          {'id': 3, 'title': 'Legacy'},
        ],
      });

      expect(feed.items.single, isA<CategoryFeedCategory>());
    });
  });

  test('buildCategoryFeedRows inserts full-width banners between pairs', () {
    final categoryA = ArticleCategoryModel(
      id: 1,
      title: 'A',
      image: '',
      order: 0,
    );
    final categoryB = ArticleCategoryModel(
      id: 2,
      title: 'B',
      image: '',
      order: 1,
    );
    const banner = AdBannerModel(
      id: 10,
      image: 'http://banner',
      linkType: 'url',
      link: 'https://example.com',
    );

    final rows = buildCategoryFeedRows([
      CategoryFeedCategory(categoryA),
      CategoryFeedCategory(categoryB),
      const CategoryFeedBanner(banner),
      CategoryFeedCategory(categoryA),
    ]);

    expect(rows, hasLength(3));
    expect(rows[0], isA<CategoryFeedPairRow>());
    expect((rows[0] as CategoryFeedPairRow).second, isNotNull);
    expect(rows[1], isA<CategoryFeedBannerRow>());
    expect(rows[2], isA<CategoryFeedPairRow>());
    expect((rows[2] as CategoryFeedPairRow).second, isNull);
  });

  test('uniqueAdBanners keeps the first banner of each id', () {
    const first = AdBannerModel(id: 1, image: 'a', linkType: 'url');
    const second = AdBannerModel(id: 2, image: 'b', linkType: 'url');
    const third = AdBannerModel(id: 3, image: 'c', linkType: 'url');

    final banners = uniqueAdBanners([
      const CategoryFeedBanner(first),
      const CategoryFeedBanner(second),
      const CategoryFeedBanner(first),
      const CategoryFeedBanner(third),
    ]);

    expect(banners.map((item) => item.id), [1, 2, 3]);
  });

  test('insertCyclingAdBanners repeats a banner after every 4 categories', () {
    final categories = List.generate(
      16,
      (index) => CategoryFeedCategory(
        ArticleCategoryModel(
          id: index,
          title: '$index',
          image: '',
          order: index,
        ),
      ),
    );
    const banners = [
      AdBannerModel(id: 1, image: 'a', linkType: 'url'),
      AdBannerModel(id: 2, image: 'b', linkType: 'url'),
      AdBannerModel(id: 3, image: 'c', linkType: 'url'),
    ];

    final items = insertCyclingAdBanners(categories, banners);
    final inserted = items.whereType<CategoryFeedBanner>().toList();

    expect(inserted.map((item) => item.banner.id), [1, 2, 3, 1]);
    expect(items.length, 20);

    final withExisting = insertCyclingAdBanners([
      categories.first,
      CategoryFeedBanner(banners.first),
    ], banners);
    expect(withExisting, hasLength(2));
  });

  test('CategoryBannersResult parses slider images and description', () {
    final result = CategoryBannersResult.fromJson({
      'data': [
        {'id': 2, 'image': 'http://img/2', 'sort_order': 2},
        {'id': 1, 'image': 'http://img/1', 'sort_order': 0},
      ],
      'meta': {'description': 'About this category'},
    });

    expect(result.description, 'About this category');
    expect(result.banners.map((item) => item.id), [1, 2]);
  });

  test(
    'buildMediaCategoryFeedRows repeats banners after every 4 categories',
    () {
      final categories = List.generate(
        13,
        (index) => MediaCategoryModel(
          id: index,
          title: '$index',
          cover: '',
          type: 'video',
        ),
      );
      const banners = [
        AdBannerModel(id: 1, image: 'a', linkType: 'url'),
        AdBannerModel(id: 2, image: 'b', linkType: 'url'),
        AdBannerModel(id: 3, image: 'c', linkType: 'url'),
      ];

      final rows = buildMediaCategoryFeedRows(categories, banners);
      final bannerRows = rows.whereType<MediaCategoryBannerRow>().toList();

      expect(bannerRows, hasLength(3));
      expect(bannerRows.map((row) => row.banner.id), [1, 2, 3]);

      final repeated = buildMediaCategoryFeedRows(
        List.generate(
          16,
          (index) => MediaCategoryModel(
            id: index,
            title: '$index',
            cover: '',
            type: 'video',
          ),
        ),
        banners,
      ).whereType<MediaCategoryBannerRow>();

      expect(repeated.map((row) => row.banner.id), [1, 2, 3, 1]);
    },
  );
}
