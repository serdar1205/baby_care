import 'package:flutter/material.dart';

import 'category_page.dart';

class ArticlesRootPage extends StatelessWidget {
  const ArticlesRootPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Вкладка "Статьи" стартует с выбора раздела
    return const SectionsPage();
  }
}
