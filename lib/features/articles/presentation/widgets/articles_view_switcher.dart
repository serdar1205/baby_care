import 'package:baby_care/features/articles/presentation/widgets/articles_view_mode.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ArticlesViewSwitcher extends StatelessWidget {
  const ArticlesViewSwitcher({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final ArticlesViewMode mode;
  final ValueChanged<ArticlesViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<ArticlesViewMode>(
          segments: [
            ButtonSegment<ArticlesViewMode>(
              value: ArticlesViewMode.list,
              icon: const Icon(Icons.view_list_rounded),
              label: Text(l10n.articles_view_list),
            ),
            ButtonSegment<ArticlesViewMode>(
              value: ArticlesViewMode.grid,
              icon: const Icon(Icons.grid_view_rounded),
              label: Text(l10n.articles_view_categories),
            ),
          ],
          selected: {mode},
          showSelectedIcon: false,
          onSelectionChanged: (selected) => onChanged(selected.first),
        ),
      ),
    );
  }
}
