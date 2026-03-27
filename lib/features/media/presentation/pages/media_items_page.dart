import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_image.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

class MediaItemsPage extends StatefulWidget {
  const MediaItemsPage({
    super.key,
    required this.categoryId,
    required this.title,
  });

  final int categoryId;
  final String title;

  @override
  State<MediaItemsPage> createState() => _MediaItemsPageState();
}

class _MediaItemsPageState extends State<MediaItemsPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<MediaFilesCubit>().load(widget.categoryId);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<MediaFilesCubit>();
    final state = cubit.state;
    if (!state.hasMore || state.isLoadingMore) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      cubit.load(widget.categoryId, page: (state.meta!.currentPage) + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: widget.title,
      child: SafeArea(
        child: BlocBuilder<MediaFilesCubit, MediaFilesState>(
          builder: (context, state) {
            if (state.status == MediaFilesStatus.loading &&
                state.items.isEmpty) {
              return const ShimmerArticleListPlaceholder(
                itemCount: 6,
                itemHeight: 80,
              );
            }
            if (state.status == MediaFilesStatus.failure &&
                state.items.isEmpty) {
              final l10n = AppLocalizations.of(context)!;
              final text =
                  (state.errorMessage == null || state.errorMessage == 'Error')
                  ? l10n.error_load_media_files
                  : l10n.error_message;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(text, textAlign: TextAlign.center),
                ),
              );
            }
            if (state.items.isEmpty) {
              return Center(
                child: Text(AppLocalizations.of(context)!.media_no_media_files),
              );
            }
            final itemCount =
                state.items.length + (state.isLoadingMore ? 1 : 0);
            final audioItems = state.items
                .where((e) => e.category?.type == 'audio')
                .toList();
            final audioIds = audioItems.map((e) => e.id).toList();
            final videoItems = state.items
                .where((e) => e.category?.type != 'audio')
                .toList();
            final videoIds = videoItems.map((e) => e.id).toList();

            return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index < state.items.length) {
                  final item = state.items[index];
                  final audioIndex = item.category?.type == 'audio'
                      ? audioItems.indexWhere((e) => e.id == item.id)
                      : -1;
                  final videoIndex = item.category?.type != 'audio'
                      ? videoItems.indexWhere((e) => e.id == item.id)
                      : -1;
                  final isAudio = item.category?.type == 'audio';
                  final audioArgs = audioIds.isEmpty
                      ? null
                      : AudioPlayerListArgs(
                          mediaIds: audioIds,
                          currentIndex: audioIndex >= 0 ? audioIndex : 0,
                        );
                  final videoArgs = videoIds.isEmpty
                      ? null
                      : AudioPlayerListArgs(
                          mediaIds: videoIds,
                          currentIndex: videoIndex >= 0 ? videoIndex : 0,
                        );

                  if (isAudio) {
                    return _MediaItemTile(
                      item: item,
                      audioListArgs: audioArgs,
                      videoListArgs: videoArgs,
                    );
                  }
                  return _VideoItemTile(item: item, listArgs: videoArgs);
                }
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _MediaItemTile extends StatelessWidget {
  const _MediaItemTile({
    required this.item,
    this.audioListArgs,
    this.videoListArgs,
  });

  final MediaFileModel item;
  final AudioPlayerListArgs? audioListArgs;
  final AudioPlayerListArgs? videoListArgs;

  @override
  Widget build(BuildContext context) {
    final isAudio = item.category?.type == 'audio';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () {
            if (isAudio) {
              context.push(
                '${AppRoutes.media}/play-audio/${item.id}',
                extra: audioListArgs,
              );
            } else {
              context.push(
                '${AppRoutes.media}/play-video/${item.id}',
                extra: videoListArgs,
              );
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ImageWithShimmer(
                    imageUrl: item.image,
                    width: 56,
                    height: 56,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoItemTile extends StatelessWidget {
  const _VideoItemTile({required this.item, this.listArgs});

  final MediaFileModel item;
  final AudioPlayerListArgs? listArgs;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        elevation: 2,
        shadowColor: Colors.black26,
        child: InkWell(
          onTap: () {
            context.push(
              '${AppRoutes.media}/play-video/${item.id}',
              extra: listArgs,
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumbnail(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.visibility_outlined,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.viewCount.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          Icons.favorite_border_rounded,
                          size: 15,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.likeCount.toString(),
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(BuildContext context) {
    final url = item.image;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url != null && url.isNotEmpty)
            CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (context, _) => Shimmer.fromColors(
                baseColor: Theme.of(context).cardColor,
                highlightColor: AppColors.success,
                child: Container(color: Colors.white),
              ),
              errorWidget: (_, __, ___) =>
                  Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
            )
          else
            Image.asset(ImageAssets.noImage, fit: BoxFit.cover),
          Center(
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
