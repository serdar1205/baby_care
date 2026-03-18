import 'package:baby_care/core/ui/app_scaffold.dart';
import 'package:baby_care/core/ui/routes/routes_path.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/core/ui/widgets/shimmer_skeleton.dart';
import 'package:baby_care/features/articles/presentation/pages/subcategory_page.dart';
import 'package:baby_care/features/media/data/models/media_category_model.dart';
import 'package:baby_care/features/media/presentation/state/media_cubit.dart';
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
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppScaffold(
      title: l10n.media_audio_section,
      child: BlocBuilder<MediaCubit, MediaState>(
        builder: (context, state) {
          if (state.status == MediaStatus.loading) {
            return const ShimmerGridPlaceholder(childAspectRatio: 1);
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
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemBuilder: (_, index) {
              final category = state.categories[index];
              return _AudioCategoryCard(category: category);
            },
          );
        },
      ),
    );
  }
}

class _AudioCategoryCard extends StatelessWidget {
  const _AudioCategoryCard({required this.category});

  final MediaCategoryModel category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        context.push(
          '${AppRoutes.media}/files/${category.id}?title=${Uri.encodeComponent(category.title)}',
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: CategoryCard(title: category.title, image: category.cover,)




      // Container(
      //   decoration: BoxDecoration(
      //     color: AppColors.card,
      //     borderRadius: BorderRadius.circular(16),
      //     border: Border.all(color: AppColors.border),
      //   ),
      //   child: Column(
      //     crossAxisAlignment: CrossAxisAlignment.stretch,
      //     children: [
      //       Expanded(
      //         child: ClipRRect(
      //           borderRadius: const BorderRadius.vertical(
      //             top: Radius.circular(15),
      //           ),
      //           child: category.cover.isNotEmpty
      //               ? Image.network(
      //                   category.cover,
      //                   fit: BoxFit.cover,
      //                   errorBuilder: (_, __, ___) =>
      //                       const Icon(Icons.audiotrack_outlined, size: 48),
      //                 )
      //               : const Icon(Icons.audiotrack_outlined, size: 48),
      //         ),
      //       ),
      //       Padding(
      //         padding: const EdgeInsets.all(8),
      //         child: Text(
      //           category.title,
      //           textAlign: TextAlign.center,
      //           maxLines: 2,
      //           overflow: TextOverflow.ellipsis,
      //         ),
      //       ),
      //     ],
      //   ),
      // ),
    );
  }
}
