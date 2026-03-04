import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:baby_care/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class ChecklistsPage extends StatelessWidget {
  const ChecklistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(l10n.checklists_title)),
      body: Center(child: Text(l10n.checklists_placeholder)),
    );
  }
}
