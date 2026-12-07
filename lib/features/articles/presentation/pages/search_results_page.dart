import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/open_article_detail.dart';
import 'package:baby_care/features/articles/presentation/state/search/search_cubit.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchResultsPage extends StatelessWidget {
  const SearchResultsPage({super.key, required this.query});

  final String query;

  bool _showSubscribeHint(BuildContext context) {
    if (context.watch<AuthBloc>().state is! Authenticated) return true;
    final profile = context.watch<ProfileCubit>().state;
    if (profile is! ProfileLoaded) return true;
    return !profile.user.isSubscribed;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showHint = _showSubscribeHint(context);
    return AppScaffold(
      title: query.isEmpty
          ? l10n.search_title
          : l10n.search_title_with_query(query),
      child: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          final content = _buildContent(context, state, l10n);
          final hintVisible =
              showHint &&
              (state.status == SearchStatus.success ||
                  state.status == SearchStatus.empty);
          if (!hintVisible) return content;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _SearchSubscribeHint(),
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    SearchState state,
    AppLocalizations l10n,
  ) {
    if (state.status == SearchStatus.loading) {
      return const ShimmerArticleListPlaceholder();
    }

    if (state.status == SearchStatus.failure) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l10n.error_message, textAlign: TextAlign.center),
        ),
      );
    }

    if (state.status == SearchStatus.empty) {
      return Center(child: Text(l10n.search_no_results));
    }

    if (state.status == SearchStatus.success && state.items.isNotEmpty) {
      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: state.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return _SearchResultItem(article: state.items[index]);
        },
      );
    }

    return const SizedBox.shrink();
  }
}

class _SearchSubscribeHint extends StatelessWidget {
  const _SearchSubscribeHint();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Text(
        AppLocalizations.of(context)!.search_subscribe_hint,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

class _SearchResultItem extends StatelessWidget {
  const _SearchResultItem({required this.article});

  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    final title = article.title ?? '';
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        final id = article.id;
        if (id == null) return;
        openArticleDetail(context, id: id, title: title);
      },
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            AspectRatio(
              aspectRatio: 12 / 9,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
                child: ImageWithShimmer(
                  imageUrl: article.coverImage,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
