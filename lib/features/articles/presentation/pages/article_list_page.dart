import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/network/content_access.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/open_article_detail.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:baby_care/features/articles/presentation/widgets/article_list_tile.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:baby_care/features/articles/presentation/widgets/articles_view_switcher.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_card.dart';
import 'package:baby_care/features/articles/presentation/widgets/category_description_slider.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class ArticlesListPage extends StatefulWidget {
  const ArticlesListPage({
    super.key,
    required this.categoryId,
    required this.title,
  });

  final String categoryId;
  final String title;

  @override
  State<ArticlesListPage> createState() => _ArticlesListPageState();
}

class _ArticlesListPageState extends State<ArticlesListPage> {
  late final int _id;
  late ArticlesViewMode _viewMode;

  @override
  void initState() {
    super.initState();
    _id = int.tryParse(widget.categoryId) ?? 0;
    _viewMode = ArticlesViewMode.fromName(
      locator<AppPreferences>().articlesViewMode(),
    );
    context.read<ArticlesCubit>().load(_id);
  }

  Future<void> _onViewModeChanged(ArticlesViewMode mode) async {
    if (mode == _viewMode) return;
    setState(() => _viewMode = mode);
    await locator<AppPreferences>().setArticlesViewMode(mode.name);
  }

  void _openArticle(ArticleModel article) {
    final id = article.id;
    if (id == null) return;
    openArticleDetail(context, id: id, title: widget.title);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ArticlesCubit, ArticlesState>(
      listener: (context, state) {
        if (state is ArticlesError && isContentAccessError(state.errorType)) {
          if (context.canPop()) context.pop();
        }
      },
      child: AppScaffold(
        title: widget.title,
        child: Column(
          children: [
            ArticlesViewSwitcher(
              mode: _viewMode,
              onChanged: _onViewModeChanged,
            ),
            Expanded(
              child: BlocBuilder<ArticlesCubit, ArticlesState>(
                builder: (context, state) => _buildContent(context, state),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ArticlesState state) {
    if (state is ArticlesLoading) {
      return _viewMode == ArticlesViewMode.grid
          ? const ShimmerGridPlaceholder(
              childAspectRatio: ArticlesViewLayout.gridChildAspectRatio,
            )
          : const ShimmerArticleListPlaceholder();
    }

    if (state is ArticlesError) {
      if (isContentAccessError(state.errorType)) {
        return const SizedBox.shrink();
      }
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            AppLocalizations.of(context)!.error_message,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (state is ArticlesEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.articles_empty));
    }

    if (state is ArticlesLoaded) {
      return Column(
        children: [
          CategoryDescriptionSlider(
            banners: state.banners,
            description: state.description,
          ),
          Expanded(
            child: state.items.isEmpty
                ? Center(
                    child: Text(AppLocalizations.of(context)!.articles_empty),
                  )
                : _viewMode == ArticlesViewMode.grid
                ? _ArticlesGridView(items: state.items, onTap: _openArticle)
                : _ArticlesListView(items: state.items, onTap: _openArticle),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _ArticlesListView extends StatelessWidget {
  const _ArticlesListView({required this.items, required this.onTap});

  final List<ArticleModel> items;
  final ValueChanged<ArticleModel> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final article = items[index];
        return ArticleListTile(
          title: article.title ?? '',
          imageUrl: article.coverImage,
          onTap: () => onTap(article),
        );
      },
    );
  }
}

class _ArticlesGridView extends StatelessWidget {
  const _ArticlesGridView({required this.items, required this.onTap});

  final List<ArticleModel> items;
  final ValueChanged<ArticleModel> onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(ArticlesViewLayout.gridPadding),
      itemCount: items.length,
      gridDelegate: ArticlesViewLayout.gridDelegate,
      itemBuilder: (context, index) {
        final article = items[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onTap(article),
          child: CategoryCard(
            title: article.title ?? '',
            image: article.coverImage,
          ),
        );
      },
    );
  }
}
