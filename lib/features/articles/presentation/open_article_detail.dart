import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/presentation/content_access_prompt.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

bool _openingArticle = false;

/// Opens an article only after the server allows it.
/// Blocked content stays on the current screen and shows login or paywall.
Future<void> openArticleDetail(
  BuildContext context, {
  required int id,
  String title = '',
}) async {
  if (_openingArticle) return;
  _openingArticle = true;
  try {
    await _openArticleDetail(context, id: id, title: title);
  } finally {
    _openingArticle = false;
  }
}

Future<void> _openArticleDetail(
  BuildContext context, {
  required int id,
  String title = '',
}) async {
  final result = await locator<ArticlesRepository>().getArticleDetails(
    id,
    skipAccessPrompt: true,
  );
  if (!context.mounted) return;

  final article = result.data;
  if (result.isSuccess && article != null && article.id != null) {
    final titleQuery = title.isEmpty
        ? ''
        : '?title=${Uri.encodeComponent(title)}';
    context.push('${AppRoutes.articles}/$id$titleQuery', extra: article);
    return;
  }

  if (isContentAccessError(result.error?.type)) {
    showBlockedContentPrompt(context);
    return;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(AppLocalizations.of(context)!.error_message)),
  );
}
