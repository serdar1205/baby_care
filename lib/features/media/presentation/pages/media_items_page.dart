import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/core/ui/widgets/app_logo.dart';
import 'package:baby_care/features/media/data/models/media_file_model.dart';
import 'package:baby_care/features/media/presentation/pages/audio_player_page.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 26, color: AppColors.primary),
        ),
        actions: const [AppLogo(), SizedBox(width: 12)],
      ),
      body: SafeArea(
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
                  return _MediaItemTile(
                    item: item,
                    audioListArgs: audioIds.isEmpty
                        ? null
                        : AudioPlayerListArgs(
                            mediaIds: audioIds,
                            currentIndex: audioIndex >= 0 ? audioIndex : 0,
                          ),
                  );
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
  const _MediaItemTile({required this.item, this.audioListArgs});

  final MediaFileModel item;
  final AudioPlayerListArgs? audioListArgs;

  @override
  Widget build(BuildContext context) {
    final isAudio = item.category?.type == 'audio';
    final icon = isAudio
        ? Icons.audiotrack_outlined
        : Icons.video_library_outlined;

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
              context.push('${AppRoutes.media}/play-video/${item.id}');
            }
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.bannerBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 32, color: AppColors.primary),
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
