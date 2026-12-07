import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/features/articles/data/models/article_details_dto.dart';
import 'package:baby_care/features/articles/presentation/state/article_detail/article_details_cubit.dart';
import 'package:baby_care/features/auth/presentation/widgets/login_bottom_sheet.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ArticleEngagementBar extends StatelessWidget {
  const ArticleEngagementBar({super.key, required this.article});

  final ArticleModel article;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        _EngagementButton(
          icon: article.isLiked ? Icons.favorite : Icons.favorite_border,
          label: '${l10n.stat_likes} ${article.likeCount ?? 0}',
          onPressed: () {
            if (promptLoginIfGuest(context)) return;
            context.read<ArticleDetailsCubit>().toggleLike();
          },
        ),
        const SizedBox(width: 12),
        _EngagementButton(
          icon: Icons.check_circle_outline,
          label: '${l10n.stat_read} ${article.readCount ?? 0}',
          onPressed: () {
            if (promptLoginIfGuest(context)) return;
            context.read<ArticleDetailsCubit>().recordRead();
          },
        ),
      ],
    );
  }
}

class _EngagementButton extends StatelessWidget {
  const _EngagementButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        ),
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
