import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/data/models/category_feed.dart';
import 'package:baby_care/features/articles/presentation/state/article_category/article_category_cubit.dart';
import 'package:baby_care/features/media/presentation/state/media_cubit.dart';
import 'package:baby_care/features/media/presentation/widgets/media_category_feed.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class AudioPage extends StatefulWidget {
  const AudioPage({super.key});

  @override
  State<AudioPage> createState() => _AudioPageState();
}

class _AudioPageState extends State<AudioPage> {
  @override
  void initState() {
    super.initState();
    context.read<MediaCubit>().loadAudioCategories();
    context.read<ArticleCategoriesCubit>().loadArticleCategoriesIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      title: l10n.media_audio_section,
      child: BlocBuilder<MediaCubit, MediaState>(
        builder: (context, state) {
          if (state.status == MediaStatus.loading) {
            return const ShimmerGridPlaceholder(
              childAspectRatio: MediaCategoryLayout.childAspectRatio,
            );
          }
          if (state.status == MediaStatus.failure) {
            final text =
                (state.errorMessage == null || state.errorMessage == 'Error')
                ? l10n.error_load_audio_categories
                : l10n.error_message;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(text, textAlign: TextAlign.center),
              ),
            );
          }
          if (state.status == MediaStatus.success && state.categories.isEmpty) {
            return Center(child: Text(l10n.media_no_audio_categories));
          }
          return BlocBuilder<ArticleCategoriesCubit, ArticleCategoriesState>(
            builder: (context, categoryState) {
              final banners = categoryState is ArticleCategoriesLoaded
                  ? uniqueAdBanners(categoryState.items)
                  : const <AdBannerModel>[];
              return MediaCategoryFeed(
                categories: state.categories,
                banners: banners,
                onCategoryTap: (category) {
                  context.push(
                    '${AppRoutes.media}/files/${category.id}?title=${Uri.encodeComponent(category.title)}',
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
