import 'package:baby_care/core/utils/open_url.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/open_article_detail.dart';
import 'package:flutter/widgets.dart';

enum BannerLinkTarget { article, url, none }

class BannerLinkAction {
  const BannerLinkAction.article(this.articleId) : url = null;

  const BannerLinkAction.url(this.url) : articleId = null;

  const BannerLinkAction.none() : articleId = null, url = null;

  final int? articleId;
  final String? url;

  BannerLinkTarget get target {
    if (articleId != null) return BannerLinkTarget.article;
    if (url != null && url!.isNotEmpty) return BannerLinkTarget.url;
    return BannerLinkTarget.none;
  }
}

abstract final class BannerLink {
  static const articleScheme = 'babejigim';
  static const articleHost = 'article';

  static int? parseArticleId(String? value) {
    if (value == null || value.isEmpty) return null;
    final uri = Uri.tryParse(value);
    if (uri == null) return null;
    if (uri.scheme != articleScheme || uri.host != articleHost) return null;
    if (uri.pathSegments.isEmpty) return null;
    return int.tryParse(uri.pathSegments.first);
  }

  static BannerLinkAction resolve(AdBannerModel banner) {
    final articleId =
        banner.articleId ??
        parseArticleId(banner.deeplink) ??
        parseArticleId(banner.link);

    if (banner.linkType == 'url') {
      final url = banner.link;
      if (url != null && url.isNotEmpty) {
        return BannerLinkAction.url(url);
      }
      return const BannerLinkAction.none();
    }

    if (articleId != null) {
      return BannerLinkAction.article(articleId);
    }
    return const BannerLinkAction.none();
  }

  static Future<void> open(BuildContext context, AdBannerModel banner) async {
    final action = resolve(banner);
    switch (action.target) {
      case BannerLinkTarget.article:
        final articleId = action.articleId;
        if (articleId == null) return;
        openArticleDetail(context, id: articleId);
      case BannerLinkTarget.url:
        await openAttachmentUrl(action.url!);
      case BannerLinkTarget.none:
        break;
    }
  }
}
